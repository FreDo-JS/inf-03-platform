-- =============================================================================
-- INF.03 — migracja 064: sprawdzian bez utraty pracy
-- Uruchom po 063. Można uruchomić ponownie. Stara wersja aplikacji działa z tą
-- migracją bez zmian, a nowa wersja aplikacji działa też przed jej wgraniem
-- (wtedy po prostu bez nowych możliwości).
--
-- 1. Limit błędnych PIN-ów liczony osobno dla urządzenia. Cała szkoła wychodzi do
--    internetu z jednego adresu, więc wspólny licznik pozwalał jednej osobie
--    zablokować wejście całej klasie.
-- 2. Limit opuszczeń okna ustawia nauczyciel (sesja praktyczna i test). 0 = bez
--    limitu, zdarzenia są tylko zapisywane. Domyślnie 2, jak dotąd.
-- 3. Praktyka: „Przywróć pracę” (practical_reopen_attempt) cofa oddanie pracy w
--    trwającej sesji i pozwala wrócić na innym komputerze tym samym imieniem.
-- 4. Praktyka: practical_late_files przyjmuje jednorazowo to, co uczeń dopisał
--    między ostatnim zapisem a „Zakończ sesję”.
-- 5. Praktyka: zapas na oddanie po czasie 30 → 90 s (ponawianie z rosnącym odstępem).
-- 6. Teoria: odpowiedzi zapisują się w trakcie (test_draft), test wraca po
--    odświeżeniu (test_resume), a po przekroczeniu limitu opuszczeń test jest
--    WSTRZYMANY do decyzji nauczyciela zamiast kończyć się na stałe.
-- 7. Teoria: nauczyciel widzi rozpoczęte i nieoddane testy, może wpuścić ucznia
--    z powrotem albo ocenić zapisane odpowiedzi.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Kolumny
-- -----------------------------------------------------------------------------

alter table practical_sessions add column if not exists leave_limit int not null default 2;
alter table practical_sessions drop constraint if exists practical_sessions_leave_limit_check;
alter table practical_sessions
  add constraint practical_sessions_leave_limit_check check (leave_limit between 0 and 20);

-- leave_base: tyle opuszczeń nauczyciel już „darował”. Licznik tab_switch_count
-- zostaje nietknięty, więc w panelu nadal widać całą historię.
alter table practical_attempts add column if not exists leave_base int not null default 0;
alter table practical_attempts drop constraint if exists practical_attempts_leave_base_check;
alter table practical_attempts
  add constraint practical_attempts_leave_base_check check (leave_base >= 0);
alter table practical_attempts add column if not exists rejoin_until timestamptz;

alter table practical_events drop constraint if exists practical_events_type_check;
alter table practical_events
  add constraint practical_events_type_check
  check (type in ('join','start','tab_hidden','focus_lost','fullscreen_exit','large_paste','submit','autosave_error',
                  'rejoin','restored','late_files'));

-- Uwaga: kolumny tests.leave_limit celowo NIE dostaje rola anon (uczeń poznaje
-- limit dopiero po PIN-ie, z open_test).
alter table tests add column if not exists leave_limit int not null default 2;
alter table tests drop constraint if exists tests_leave_limit_check;
alter table tests add constraint tests_leave_limit_check check (leave_limit between 0 and 20);

alter table pin_failures add column if not exists device text;
alter table pin_failures drop constraint if exists pin_failures_device_check;
alter table pin_failures
  add constraint pin_failures_device_check check (device is null or char_length(device) <= 64);

alter table test_sessions add column if not exists draft_answers jsonb;
alter table test_sessions add column if not exists draft_at timestamptz;
alter table test_sessions add column if not exists tab_switches int not null default 0;
alter table test_sessions add column if not exists leave_base int not null default 0;
alter table test_sessions add column if not exists locked_at timestamptz;
alter table test_sessions add column if not exists resumes int not null default 0;
alter table test_sessions drop constraint if exists test_sessions_draft_check;
alter table test_sessions
  add constraint test_sessions_draft_check check (
    draft_answers is null
    or (jsonb_typeof(draft_answers) = 'array' and length(draft_answers::text) <= 60000)
  );
alter table test_sessions drop constraint if exists test_sessions_leaves_check;
alter table test_sessions
  add constraint test_sessions_leaves_check check (
    tab_switches between 0 and 1000 and leave_base between 0 and 1000 and resumes >= 0
  );

-- -----------------------------------------------------------------------------
-- 2. practical_join — limit na urządzenie + powrót po „Przywróć pracę”
-- -----------------------------------------------------------------------------
-- Limity błędnych PIN-ów na minutę: 10 z jednego urządzenia, 100 z jednego adresu.
-- Urządzenie to losowy identyfikator z przeglądarki, więc da się go podrobić —
-- dlatego zostaje też limit adresu (ochrona przed zgadywaniem PIN-u skryptem).
-- Stary klient nie wysyła p_device: ma wtedy wspólny licznik „bez urządzenia” i
-- zachowuje się jak przed tą migracją.

drop function if exists public.practical_join(text, text);
create or replace function public.practical_join(p_pin text, p_name text, p_device text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ip text := public.client_ip();
  v_ip_hash text;
  v_device_hash text;
  v_window timestamptz := date_trunc('minute', now());
  v_session practical_sessions%rowtype;
  v_name text;
  v_token text;
  v_attempt practical_attempts%rowtype;
  v_task practical_tasks%rowtype;
begin
  v_ip_hash := public.practical_token_hash(v_ip);
  v_device_hash := public.practical_token_hash(v_ip || '|' || left(coalesce(p_device, ''), 64));
  delete from join_rate_limits where window_start < now() - interval '1 hour';

  if coalesce((select count from join_rate_limits where ip_hash = v_device_hash and window_start = v_window), 0) >= 10
     or coalesce((select count from join_rate_limits where ip_hash = v_ip_hash and window_start = v_window), 0) >= 100 then
    return jsonb_build_object('ok', false, 'reason', 'rate_limited');
  end if;

  if p_pin is not null and p_pin ~ '^[0-9]{6}$' then
    select * into v_session from practical_sessions
    where pin = p_pin and status <> 'finished'
    order by created_at desc limit 1;
  end if;

  if v_session.id is null then
    insert into join_rate_limits (ip_hash, window_start, count)
    values (v_ip_hash, v_window, 1), (v_device_hash, v_window, 1)
    on conflict (ip_hash, window_start) do update set count = join_rate_limits.count + 1;
    return jsonb_build_object('ok', false, 'reason', 'bad_pin');
  end if;

  -- Nie pozwalamy dołączać po upływie czasu sesji (PIN był dobry, więc nie liczy się jako pomyłka)
  if v_session.ends_at is not null and now() > v_session.ends_at then
    return jsonb_build_object('ok', false, 'reason', 'session_ended');
  end if;

  -- imię (wyjątek invalid_name przechodzi do klienta jako błąd)
  v_name := public.practical_clean_name(p_name);

  select * into v_attempt from practical_attempts
  where session_id = v_session.id and lower(student_name) = lower(v_name)
  for update;
  if found then
    -- Nauczyciel kliknął „Przywróć pracę”: przez 15 minut to imię może wrócić, także na
    -- innym komputerze. Token się zmienia, więc poprzednie urządzenie traci dostęp.
    if v_attempt.status = 'in_progress' and v_attempt.rejoin_until is not null and v_attempt.rejoin_until > now() then
      v_token := public.practical_new_token();
      update practical_attempts
      set attempt_token_hash = public.practical_token_hash(v_token), rejoin_until = null
      where id = v_attempt.id
      returning * into v_attempt;
      insert into practical_events (attempt_id, type) values (v_attempt.id, 'join');
      return jsonb_build_object('ok', true, 'attempt_token', v_token, 'state', public.practical_attempt_state(v_attempt));
    end if;
    return jsonb_build_object('ok', false, 'reason', 'name_taken');
  end if;

  select * into v_task from practical_tasks where id = v_session.task_id;

  v_token := public.practical_new_token();
  insert into practical_attempts (session_id, student_name, attempt_token_hash, result_token, files)
  values (v_session.id, v_name, public.practical_token_hash(v_token), public.practical_new_token(), v_task.files)
  returning * into v_attempt;

  insert into practical_events (attempt_id, type) values (v_attempt.id, 'join');

  return jsonb_build_object('ok', true, 'attempt_token', v_token, 'state', public.practical_attempt_state(v_attempt));
end;
$$;
revoke all on function public.practical_join(text, text, text) from public;
grant execute on function public.practical_join(text, text, text) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 3. Stan i czas pracy praktycznej — z limitem opuszczeń
-- -----------------------------------------------------------------------------

create or replace function public.practical_attempt_state(p_attempt practical_attempts)
returns jsonb
language sql
stable
set search_path = public
as $$
  select jsonb_build_object(
    'attempt_id', p_attempt.id,
    'student_name', p_attempt.student_name,
    'status', p_attempt.status,
    -- aplikacja dokłada obrazy z 'task.files'; tu zostają tylko obrazy dodane przez ucznia
    'files', (
      select coalesce(jsonb_agg(f order by ord), '[]'::jsonb)
      from jsonb_array_elements(p_attempt.files) with ordinality as x(f, ord)
      where f->>'name' !~ '\.(png|jpg|jpeg|gif|webp)$'
         or not exists (select 1 from jsonb_array_elements(t.files) z where z->>'name' = f->>'name')
    ),
    'result_token', p_attempt.result_token,
    'tab_switch_count', p_attempt.tab_switch_count,
    'leaves_used', greatest(p_attempt.tab_switch_count - p_attempt.leave_base, 0),
    'last_saved_at', p_attempt.last_saved_at,
    'ended_reason', p_attempt.ended_reason,
    'session', jsonb_build_object(
      'id', s.id,
      'status', s.status,
      'allow_paste', s.allow_paste,
      'minutes', s.minutes,
      'leave_limit', s.leave_limit,
      'started_at', s.started_at,
      'ends_at', s.ends_at,
      'server_now', now()
    ),
    'task', case when s.status = 'lobby'
      then public.practical_task_public(t) || jsonb_build_object('files', public.practical_without_images(t.files))
      else public.practical_task_public(t) end
  )
  from practical_sessions s
  join practical_tasks t on t.id = s.task_id
  where s.id = p_attempt.session_id;
$$;

create or replace function public.practical_time(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token);
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;

  return jsonb_build_object(
    'server_now', now(),
    'ends_at', v_session.ends_at,
    'session_status', v_session.status,
    'attempt_status', v_attempt.status,
    'ended_reason', v_attempt.ended_reason,
    'tab_switch_count', v_attempt.tab_switch_count,
    'leaves_used', greatest(v_attempt.tab_switch_count - v_attempt.leave_base, 0),
    'leave_limit', v_session.leave_limit
  );
end;
$$;
revoke all on function public.practical_time(text) from public;
grant execute on function public.practical_time(text) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 4. Zapis, zdarzenia i oddanie pracy — limit opuszczeń z sesji, dłuższy zapas
-- -----------------------------------------------------------------------------

-- Wspólna kontrola plików ucznia (ta sama dla zapisu, oddania i dosłania)
create or replace function public.practical_check_files(p_task practical_tasks, p_files jsonb)
returns void
language plpgsql
stable
set search_path = public
as $$
declare
  v_name text;
begin
  if not public.practical_files_valid(p_files) then
    raise exception 'invalid_files' using errcode = '22023';
  end if;
  if not p_task.allow_new_files then
    for v_name in select f->>'name' from jsonb_array_elements(p_files) f loop
      if not exists (select 1 from jsonb_array_elements(p_task.files) tf where tf->>'name' = v_name) then
        raise exception 'unexpected_file' using errcode = '22023';
      end if;
    end loop;
  end if;
  perform public.practical_enforce_locked_files(p_task, p_files);
end;
$$;
revoke all on function public.practical_check_files(practical_tasks, jsonb) from public, anon, authenticated;

create or replace function public.practical_save(p_token text, p_files jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
  v_task practical_tasks%rowtype;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then raise exception 'attempt_invalid' using errcode = '22023'; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'already_submitted' using errcode = '22023'; end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  if v_session.leave_limit > 0 and v_attempt.tab_switch_count - v_attempt.leave_base >= v_session.leave_limit then
    raise exception 'tab_switch_limit' using errcode = '22023';
  end if;
  if v_session.status <> 'active' then raise exception 'session_not_active' using errcode = '22023'; end if;
  if v_session.ends_at is not null and now() > v_session.ends_at + interval '30 seconds' then
    raise exception 'time_up' using errcode = '22023';
  end if;

  select * into v_task from practical_tasks where id = v_session.task_id;
  perform public.practical_check_files(v_task, p_files);

  -- throttled = NIC nie zapisano; klient ponawia za chwilę
  if v_attempt.last_saved_at is not null and v_attempt.last_saved_at > now() - interval '1 second' then
    return jsonb_build_object('ok', true, 'throttled', true, 'saved_at', v_attempt.last_saved_at,
      'server_now', now(), 'ends_at', v_session.ends_at);
  end if;

  update practical_attempts set files = p_files, last_saved_at = now() where id = v_attempt.id;
  return jsonb_build_object('ok', true, 'saved_at', now(), 'server_now', now(), 'ends_at', v_session.ends_at);
end;
$$;
revoke all on function public.practical_save(text, jsonb) from public;
grant execute on function public.practical_save(text, jsonb) to anon, authenticated;

create or replace function public.practical_event(p_token text, p_type text, p_details jsonb default '{}'::jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_limit int;
  v_events int;
  v_details jsonb;
begin
  if p_type not in ('start','tab_hidden','focus_lost','fullscreen_exit','large_paste','autosave_error','rejoin') then
    raise exception 'invalid_event' using errcode = '22023';
  end if;

  -- do dziennika trafiają tylko znane, krótkie pola (bez treści wklejenia)
  v_details := coalesce(p_details, '{}'::jsonb);
  v_details := jsonb_strip_nulls(jsonb_build_object(
    'length', case when jsonb_typeof(v_details->'length') = 'number'
                   then least((v_details->>'length')::numeric, 1000000) else null end,
    'file',   left(nullif(v_details->>'file', ''), 40)
  ));

  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;
  if v_attempt.status <> 'in_progress' or v_attempt.submitted_at is not null then
    raise exception 'already_submitted' using errcode = '22023';
  end if;
  select leave_limit into v_limit from practical_sessions where id = v_attempt.session_id;

  select count(*) into v_events from practical_events where attempt_id = v_attempt.id;
  if v_events < 500 then
    insert into practical_events (attempt_id, type, details) values (v_attempt.id, p_type, v_details);

    -- 'rejoin' = powrót po dłuższej przerwie (zamknięta karta, padł komputer). Liczy się
    -- jak opuszczenie okna, ale sam nigdy nie kończy pracy: awaria nie może jej zabrać.
    if p_type in ('tab_hidden', 'focus_lost', 'fullscreen_exit')
       or (p_type = 'rejoin' and (v_limit = 0 or v_attempt.tab_switch_count - v_attempt.leave_base + 1 < v_limit)) then
      update practical_attempts set tab_switch_count = tab_switch_count + 1
      where id = v_attempt.id returning * into v_attempt;
    elsif p_type = 'large_paste' then
      update practical_attempts set large_paste_count = large_paste_count + 1
      where id = v_attempt.id returning * into v_attempt;
    end if;
  end if;

  return jsonb_build_object('ok', true,
    'capped', v_events >= 500,
    'tab_switch_count', v_attempt.tab_switch_count,
    'large_paste_count', v_attempt.large_paste_count,
    'leaves_used', greatest(v_attempt.tab_switch_count - v_attempt.leave_base, 0),
    'leave_limit', v_limit,
    'should_end', v_limit > 0 and v_attempt.tab_switch_count - v_attempt.leave_base >= v_limit);
end;
$$;
revoke all on function public.practical_event(text, text, jsonb) from public;
grant execute on function public.practical_event(text, text, jsonb) to anon, authenticated;

create or replace function public.practical_submit(p_token text, p_files jsonb, p_reason text default 'completed')
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
  v_task practical_tasks%rowtype;
  v_reason text;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;
  if v_attempt.status <> 'in_progress' then
    return jsonb_build_object('ok', true, 'already', true, 'result_token', v_attempt.result_token,
      'ended_reason', v_attempt.ended_reason);
  end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  if v_session.status <> 'active' then
    raise exception 'session_not_active' using errcode = '22023';
  end if;

  -- Klient nie może podszyć się pod 'teacher_ended' (ustawia to wyłącznie practical_finish_session)
  v_reason := case when p_reason in ('completed', 'time_up', 'tab_switch') then p_reason else 'completed' end;

  -- Przekroczony limit opuszczeń zawsze oznacza zakończenie przez tab_switch
  if v_session.leave_limit > 0 and v_attempt.tab_switch_count - v_attempt.leave_base >= v_session.leave_limit then
    v_reason := 'tab_switch';
  end if;

  -- Zapas 90 s: gdy cała klasa oddaje naraz, przeglądarki ponawiają z rosnącym odstępem.
  -- Edytor blokuje się równo z końcem czasu, więc zapas nie daje dodatkowej pracy.
  if v_session.ends_at is not null and now() > v_session.ends_at + interval '90 seconds' then
    if v_reason <> 'tab_switch' then
      v_reason := 'time_up';
    end if;
  elsif p_files is not null then
    select * into v_task from practical_tasks where id = v_session.task_id;
    perform public.practical_check_files(v_task, p_files);
    update practical_attempts set files = p_files where id = v_attempt.id;
  end if;

  update practical_attempts
  set status = 'submitted', submitted_at = now(), ended_reason = v_reason, last_saved_at = now(), rejoin_until = null
  where id = v_attempt.id
  returning * into v_attempt;

  insert into practical_events (attempt_id, type, details)
  values (v_attempt.id, 'submit', jsonb_build_object('reason', v_reason));

  return jsonb_build_object('ok', true, 'result_token', v_attempt.result_token, 'ended_reason', v_reason);
end;
$$;
revoke all on function public.practical_submit(text, jsonb, text) from public;
grant execute on function public.practical_submit(text, jsonb, text) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 5. practical_late_files — dosłanie końcówki po „Zakończ sesję”
-- -----------------------------------------------------------------------------
-- Nauczyciel kończy sesję w pół zdania ucznia, a przeglądarka dowiaduje się o tym
-- po kilkunastu sekundach. Raz i tylko do 90 s od zakończenia wolno dosłać to, co
-- było w edytorze. Warunek „przed przydziałem cudzej pracy” pilnuje, żeby nikt nie
-- poprawił swojej pracy po obejrzeniu cudzej w ocenie koleżeńskiej.

create or replace function public.practical_late_files(p_token text, p_files jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
  v_task practical_tasks%rowtype;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;

  if v_attempt.status <> 'submitted'
     or v_attempt.ended_reason is distinct from 'teacher_ended'
     or v_attempt.submitted_at is null
     or now() > v_attempt.submitted_at + interval '90 seconds'
     or exists (select 1 from practical_events where attempt_id = v_attempt.id and type = 'late_files')
     or exists (select 1 from practical_peer_reviews where reviewer_attempt_id = v_attempt.id) then
    return jsonb_build_object('ok', false, 'reason', 'too_late');
  end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  select * into v_task from practical_tasks where id = v_session.task_id;
  perform public.practical_check_files(v_task, p_files);

  update practical_attempts set files = p_files, last_saved_at = now() where id = v_attempt.id;
  insert into practical_events (attempt_id, type) values (v_attempt.id, 'late_files');
  return jsonb_build_object('ok', true);
end;
$$;
revoke all on function public.practical_late_files(text, jsonb) from public;
grant execute on function public.practical_late_files(text, jsonb) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 6. practical_reopen_attempt — „Przywróć pracę” (nauczyciel)
-- -----------------------------------------------------------------------------

create or replace function public.practical_reopen_attempt(p_attempt_id uuid)
returns jsonb
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
  v_until timestamptz := now() + interval '15 minutes';
begin
  if not public.is_admin() then raise exception 'not_authorized' using errcode = '42501'; end if;

  select * into v_attempt from practical_attempts where id = p_attempt_id for update;
  if not found then raise exception 'attempt_not_found' using errcode = 'P0002'; end if;
  select * into v_session from practical_sessions where id = v_attempt.session_id;

  -- poczekalnia: uczeń może stracić dostęp jeszcze przed startem
  if v_session.status = 'finished' or (v_session.ends_at is not null and now() > v_session.ends_at) then
    raise exception 'session_not_active' using errcode = '22023';
  end if;
  if v_attempt.status not in ('in_progress', 'submitted', 'auto_checked') then
    raise exception 'attempt_reviewed' using errcode = '22023';
  end if;

  update practical_attempts
  set status = 'in_progress', submitted_at = null, ended_reason = null,
      auto_results = '[]'::jsonb, auto_checked_at = null, final_percent = null,
      leave_base = tab_switch_count, rejoin_until = v_until
  where id = p_attempt_id;

  return jsonb_build_object('ok', true, 'rejoin_until', v_until);
end;
$$;
revoke all on function public.practical_reopen_attempt(uuid) from public, anon;
grant execute on function public.practical_reopen_attempt(uuid) to authenticated;

-- Dziennik zdarzeń jest dla zalogowanych tylko do odczytu, więc wpis robi wyzwalacz.
create or replace function public.practical_attempt_restored()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into practical_events (attempt_id, type) values (new.id, 'restored');
  return null;
end;
$$;
revoke all on function public.practical_attempt_restored() from public, anon, authenticated;

drop trigger if exists practical_attempt_restored on practical_attempts;
create trigger practical_attempt_restored
  after update of rejoin_until on practical_attempts
  for each row
  when (new.rejoin_until is not null and new.rejoin_until is distinct from old.rejoin_until)
  execute function public.practical_attempt_restored();

-- -----------------------------------------------------------------------------
-- 7. open_test — limit na urządzenie, limit opuszczeń w odpowiedzi
-- -----------------------------------------------------------------------------
-- Limity błędnych PIN-ów na 5 minut: 20 z urządzenia, 150 z adresu, 300 na test.
-- Zmiana PIN-u przez nauczyciela nadal zeruje wszystkie liczniki.

drop function if exists public.open_test(uuid, text);
create or replace function public.open_test(p_test_id uuid, p_pin text, p_device text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ip text := public.client_ip();
  v_device text;
  v_test tests%rowtype;
  v_pin text;
  v_session uuid;
  v_dev_bad int;
  v_ip_bad int;
  v_all_bad int;
begin
  select * into v_test from tests where id = p_test_id;
  if not found then
    return jsonb_build_object('ok', false, 'reason', 'not_found');
  end if;
  v_device := public.practical_token_hash(v_ip || '|' || left(coalesce(p_device, ''), 64));

  select count(*) filter (where ip = v_ip and device = v_device),
         count(*) filter (where ip = v_ip),
         count(*)
  into v_dev_bad, v_ip_bad, v_all_bad
  from pin_failures
  where test_id = p_test_id and created_at > now() - interval '5 minutes';
  if v_dev_bad >= 20 or v_ip_bad >= 150 or v_all_bad >= 300 then
    return jsonb_build_object('ok', false, 'reason', 'rate_limited');
  end if;

  select pin into v_pin from test_keys where test_id = p_test_id;
  if v_pin is null or p_pin is null or p_pin !~ '^[0-9]{6}$' or p_pin <> v_pin then
    insert into pin_failures (test_id, ip, device) values (p_test_id, v_ip, v_device);
    return jsonb_build_object('ok', false, 'reason', 'bad_pin');
  end if;

  -- sprzątanie starych wpisów
  delete from test_sessions where created_at < now() - interval '2 days';
  delete from pin_failures where created_at < now() - interval '1 day';

  insert into test_sessions (test_id) values (p_test_id) returning id into v_session;

  return jsonb_build_object(
    'ok', true,
    'session_id', v_session,
    'title', v_test.title,
    'time_limit', v_test.time_limit,
    'questions', v_test.questions,
    'leave_limit', v_test.leave_limit
  );
end;
$$;
revoke all on function public.open_test(uuid, text, text) from public;
grant execute on function public.open_test(uuid, text, text) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 8. Test teoretyczny: zapis w trakcie i powrót po odświeżeniu
-- -----------------------------------------------------------------------------
-- Kluczem jest losowy identyfikator sesji, wydany po PIN-ie (jak w quiz_time i
-- submit_attempt). Zapis w trakcie niczego nie ocenia i nie zdradza poprawnych
-- odpowiedzi. Odpowiedzi zapisane przed blokadą zostają zamrożone.

create or replace function public.test_draft(p_session_id uuid, p_answers jsonb default null, p_tab_switches int default 0)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_s test_sessions%rowtype;
  v_limit int;
  v_total int;
  v_leave_limit int;
  v_leaves int;
begin
  select * into v_s from test_sessions where id = p_session_id for update;
  if not found or v_s.started_at is null then
    raise exception 'session_invalid' using errcode = '22023';
  end if;
  select time_limit, question_count, leave_limit into v_limit, v_total, v_leave_limit from tests where id = v_s.test_id;

  if v_s.submitted_at is null and now() <= v_s.started_at + make_interval(secs => v_limit + 300) then
    v_leaves := greatest(v_s.tab_switches, least(greatest(coalesce(p_tab_switches, 0), 0), 1000));

    if p_answers is not null and v_s.locked_at is null then
      if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) > v_total
         or length(p_answers::text) > 60000 then
        raise exception 'invalid_answers' using errcode = '22023';
      end if;
      v_s.draft_answers := p_answers;
      v_s.draft_at := now();
    end if;

    if v_s.locked_at is null and v_leave_limit > 0 and v_leaves - v_s.leave_base >= v_leave_limit then
      v_s.locked_at := now();
    end if;

    update test_sessions
    set draft_answers = v_s.draft_answers, draft_at = v_s.draft_at, tab_switches = v_leaves, locked_at = v_s.locked_at
    where id = p_session_id
    returning * into v_s;
  end if;

  return jsonb_build_object(
    'server_now', now(),
    'started_at', v_s.started_at,
    'ends_at', v_s.started_at + make_interval(secs => v_limit),
    'submitted', v_s.submitted_at is not null,
    'tab_switches', v_s.tab_switches,
    'leaves_used', greatest(v_s.tab_switches - v_s.leave_base, 0),
    'leave_limit', v_leave_limit,
    'locked', v_s.locked_at is not null
  );
end;
$$;
revoke all on function public.test_draft(uuid, jsonb, int) from public;
grant execute on function public.test_draft(uuid, jsonb, int) to anon, authenticated;

create or replace function public.test_resume(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_s test_sessions%rowtype;
  v_test tests%rowtype;
begin
  select * into v_s from test_sessions where id = p_session_id for update;
  if not found or v_s.started_at is null then
    return jsonb_build_object('ok', false, 'reason', 'not_found');
  end if;
  if v_s.submitted_at is not null then
    return jsonb_build_object('ok', false, 'reason', 'submitted');
  end if;
  select * into v_test from tests where id = v_s.test_id;
  if now() > v_s.started_at + make_interval(secs => v_test.time_limit + 300) then
    return jsonb_build_object('ok', false, 'reason', 'expired');
  end if;

  update test_sessions set resumes = least(resumes + 1, 1000000) where id = p_session_id;

  return jsonb_build_object(
    'ok', true,
    'session_id', v_s.id,
    'test_id', v_s.test_id,
    'student_name', v_s.student_name,
    'title', v_test.title,
    'time_limit', v_test.time_limit,
    'questions', v_test.questions,
    'answers', v_s.draft_answers,
    'server_now', now(),
    'started_at', v_s.started_at,
    'ends_at', v_s.started_at + make_interval(secs => v_test.time_limit),
    'tab_switches', v_s.tab_switches,
    'leaves_used', greatest(v_s.tab_switches - v_s.leave_base, 0),
    'leave_limit', v_test.leave_limit,
    'locked', v_s.locked_at is not null
  );
end;
$$;
revoke all on function public.test_resume(uuid) from public;
grant execute on function public.test_resume(uuid) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 9. Panel nauczyciela: testy rozpoczęte i nieoddane
-- -----------------------------------------------------------------------------
-- test_sessions jest niedostępna przez API także dla nauczyciela, więc panel
-- korzysta wyłącznie z tych trzech funkcji, a każda sprawdza is_admin().

create or replace function public.test_sessions_open()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then raise exception 'not_authorized' using errcode = '42501'; end if;
  return coalesce((
    select jsonb_agg(x.w order by x.started_at desc)
    from (
      select s.started_at, jsonb_build_object(
        'id', s.id,
        'student_name', s.student_name,
        'test_title', t.title,
        'started_at', s.started_at,
        'ends_at', s.started_at + make_interval(secs => t.time_limit),
        'saved_at', s.draft_at,
        'answered', (
          select count(*) from jsonb_array_elements(coalesce(s.draft_answers, '[]'::jsonb)) a
          where case jsonb_typeof(a)
            when 'string' then btrim(a #>> '{}') <> ''
            when 'array' then exists (select 1 from jsonb_array_elements_text(a) e where btrim(coalesce(e, '')) <> '')
            else false end
        ),
        'total', t.question_count,
        'tab_switches', s.tab_switches,
        'resumes', s.resumes,
        'locked', s.locked_at is not null
      ) as w
      from test_sessions s
      join tests t on t.id = s.test_id
      where s.started_at is not null and s.submitted_at is null
        and s.created_at > now() - interval '2 days'
      order by s.started_at desc
      limit 200
    ) x
  ), '[]'::jsonb);
end;
$$;
revoke all on function public.test_sessions_open() from public, anon;
grant execute on function public.test_sessions_open() to authenticated;

-- wpuszczenie ucznia z powrotem po blokadzie
create or replace function public.test_session_allow(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then raise exception 'not_authorized' using errcode = '42501'; end if;
  update test_sessions
  set locked_at = null, leave_base = tab_switches
  where id = p_session_id and started_at is not null and submitted_at is null;
  if not found then raise exception 'session_invalid' using errcode = '22023'; end if;
  return jsonb_build_object('ok', true);
end;
$$;
revoke all on function public.test_session_allow(uuid) from public, anon;
grant execute on function public.test_session_allow(uuid) to authenticated;

-- ocena zapisanych odpowiedzi, gdy uczeń nie zdążył albo nie mógł oddać
create or replace function public.test_session_grade(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_s test_sessions%rowtype;
  v_limit int;
  v_used int;
begin
  if not public.is_admin() then raise exception 'not_authorized' using errcode = '42501'; end if;
  select * into v_s from test_sessions where id = p_session_id for update;
  if not found or v_s.started_at is null then raise exception 'session_invalid' using errcode = '22023'; end if;
  if v_s.submitted_at is not null then raise exception 'duplicate_attempt' using errcode = '23505'; end if;
  select time_limit into v_limit from tests where id = v_s.test_id;

  -- uczeń właśnie pisze: ocena odebrałaby mu resztę czasu
  if v_s.locked_at is null and v_s.draft_at > now() - interval '40 seconds'
     and now() < v_s.started_at + make_interval(secs => v_limit) then
    raise exception 'session_in_progress' using errcode = '22023';
  end if;

  -- submit_attempt liczy czas od started_at do teraz i odrzuca stare sesje, więc
  -- przesuwamy start tak, żeby zostało tyle czasu, ile uczeń naprawdę pisał.
  v_used := least(greatest(extract(epoch from coalesce(v_s.draft_at, v_s.started_at) - v_s.started_at)::int, 0), v_limit);
  update test_sessions set started_at = now() - make_interval(secs => v_used) where id = p_session_id;

  return public.submit_attempt(p_session_id, coalesce(v_s.draft_answers, '[]'::jsonb),
    case when v_s.locked_at is not null then 'tab_switch' else 'time_up' end, v_s.tab_switches);
end;
$$;
revoke all on function public.test_session_grade(uuid) from public, anon;
grant execute on function public.test_session_grade(uuid) to authenticated;
