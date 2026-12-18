-- Utwardzenie bezpieczeństwa (audyt po migracjach 026-056):
-- 1. Ograniczenie polityki "public read tests" wyłącznie do roli anon (zalogowany nie-admin
--    nie może odczytać tests.questions bez PIN-u).
-- 2. Blokada modyfikacji pliku bazy startowej (baza.sql) w zadaniach SQL/PHP podczas
--    practical_save i practical_submit oraz wymuszenie wzorcowego baza.sql w peer review.
-- 3. Bramka status = 'finished' w practical_peer_state (brak podglądu cudzych prac w trakcie egzaminu).
-- 4. Pełna walidacja practical_submit (status active, allow_new_files, odrzucenie teacher_ended,
--    wymuszenie tab_switch przy tab_switch_count >= 2).
-- 5. Odrzucanie practical_event po oddaniu pracy oraz practical_save po >= 2 zmianach karty.
-- 6. practical_join: blokada po ends_at oraz zliczanie w limicie 10/min/IP wyłącznie nieudanych prób
--    (szkolna pracownia za jednym NAT nie blokuje 11. ucznia z poprawnym PIN-em).
-- 7. Limity rozmiaru tablic i napisów w submit_attempt i diagnostic_grade (ochrona przed DoS).
-- 8. Skrócenie okna na start zegara w begin_session z 3 godzin do 5 minut.

-- =============================================================================
-- 1. Polityka RLS na tests: tylko anon (admini mają osobną "admin write tests")
-- =============================================================================

drop policy if exists "public read tests" on tests;
create policy "public read tests" on tests for select to anon using (true);

-- =============================================================================
-- 2. Ochrona zablokowanego pliku schematu (baza.sql) w zadaniach SQL/PHP
-- =============================================================================

create or replace function public.practical_enforce_locked_files(
  p_task practical_tasks,
  p_files jsonb
)
returns void
language plpgsql
immutable
set search_path = public
as $$
declare
  v_locked jsonb;
  v_student jsonb;
begin
  if p_task.runtime not in ('sql', 'php') then
    return;
  end if;

  select f into v_locked
  from jsonb_array_elements(p_task.files) f
  where lower(f->>'name') = 'baza.sql'
  limit 1;

  if v_locked is null then
    return;
  end if;

  select f into v_student
  from jsonb_array_elements(p_files) f
  where lower(f->>'name') = 'baza.sql'
  limit 1;

  if v_student is null or (v_student->>'content') is distinct from (v_locked->>'content') then
    raise exception 'locked_file_modified' using errcode = '22023';
  end if;
end;
$$;
revoke all on function public.practical_enforce_locked_files(practical_tasks, jsonb) from public, anon, authenticated;

create or replace function public.practical_restore_locked_files(
  p_task practical_tasks,
  p_files jsonb
)
returns jsonb
language plpgsql
immutable
set search_path = public
as $$
declare
  v_locked jsonb;
  v_out jsonb;
begin
  if p_task.runtime not in ('sql', 'php') or p_files is null or jsonb_typeof(p_files) <> 'array' then
    return p_files;
  end if;

  select f into v_locked
  from jsonb_array_elements(p_task.files) f
  where lower(f->>'name') = 'baza.sql'
  limit 1;

  if v_locked is null then
    return p_files;
  end if;

  select coalesce(jsonb_agg(
    case when lower(f->>'name') = 'baza.sql' then v_locked else f end
    order by ord
  ), '[]'::jsonb)
  into v_out
  from jsonb_array_elements(p_files) with ordinality as t(f, ord);

  if not exists (select 1 from jsonb_array_elements(v_out) f where lower(f->>'name') = 'baza.sql') then
    v_out := v_out || jsonb_build_array(v_locked);
  end if;

  return v_out;
end;
$$;
revoke all on function public.practical_restore_locked_files(practical_tasks, jsonb) from public, anon, authenticated;

-- =============================================================================
-- 3. practical_join: blokada po ends_at + rate limit tylko dla nieudanych prób
-- =============================================================================

create or replace function public.practical_join(p_pin text, p_name text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ip text := public.client_ip();
  v_ip_hash text;
  v_window timestamptz := date_trunc('minute', now());
  v_count int;
  v_session practical_sessions%rowtype;
  v_name text;
  v_token text;
  v_attempt practical_attempts%rowtype;
  v_task practical_tasks%rowtype;
begin
  v_ip_hash := public.practical_token_hash(v_ip);
  delete from join_rate_limits where window_start < now() - interval '1 hour';

  -- Sprawdzamy bieżącą liczbę NIEUDANYCH prób PIN-u w tej minucie (10/min/IP).
  -- Udane wejścia nie obciążają licznika, więc 30-osobowa pracownia za jednym NAT
  -- może dołączyć z poprawnym PIN-em bez blokady po 10. uczniu.
  select coalesce(count, 0) into v_count
  from join_rate_limits
  where ip_hash = v_ip_hash and window_start = v_window;

  if coalesce(v_count, 0) >= 10 then
    return jsonb_build_object('ok', false, 'reason', 'rate_limited');
  end if;

  if p_pin is null or p_pin !~ '^[0-9]{6}$' then
    insert into join_rate_limits (ip_hash, window_start, count) values (v_ip_hash, v_window, 1)
    on conflict (ip_hash, window_start) do update set count = join_rate_limits.count + 1;
    return jsonb_build_object('ok', false, 'reason', 'bad_pin');
  end if;

  select * into v_session from practical_sessions
  where pin = p_pin and status <> 'finished'
  order by created_at desc limit 1;

  if not found then
    insert into join_rate_limits (ip_hash, window_start, count) values (v_ip_hash, v_window, 1)
    on conflict (ip_hash, window_start) do update set count = join_rate_limits.count + 1;
    return jsonb_build_object('ok', false, 'reason', 'bad_pin');
  end if;

  -- Nie pozwalamy dołączać po upływie czasu sesji
  if v_session.ends_at is not null and now() > v_session.ends_at then
    insert into join_rate_limits (ip_hash, window_start, count) values (v_ip_hash, v_window, 1)
    on conflict (ip_hash, window_start) do update set count = join_rate_limits.count + 1;
    return jsonb_build_object('ok', false, 'reason', 'session_ended');
  end if;

  -- imię (wyjątek invalid_name przechodzi do klienta jako błąd)
  v_name := public.practical_clean_name(p_name);

  select * into v_attempt from practical_attempts
  where session_id = v_session.id and lower(student_name) = lower(v_name);
  if found then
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
revoke all on function public.practical_join(text, text) from public;
grant execute on function public.practical_join(text, text) to anon, authenticated;

-- =============================================================================
-- 4. practical_save: blokada po tab_switch_count >= 2 oraz blokada zmian baza.sql
-- =============================================================================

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
  v_name text;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then raise exception 'attempt_invalid' using errcode = '22023'; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'already_submitted' using errcode = '22023'; end if;
  if v_attempt.tab_switch_count >= 2 then raise exception 'tab_switch_limit' using errcode = '22023'; end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  if v_session.status <> 'active' then raise exception 'session_not_active' using errcode = '22023'; end if;
  if v_session.ends_at is not null and now() > v_session.ends_at + interval '30 seconds' then
    raise exception 'time_up' using errcode = '22023';
  end if;

  if not public.practical_files_valid(p_files) then raise exception 'invalid_files' using errcode = '22023'; end if;

  select * into v_task from practical_tasks where id = v_session.task_id;
  if not v_task.allow_new_files then
    for v_name in select f->>'name' from jsonb_array_elements(p_files) f loop
      if not exists (select 1 from jsonb_array_elements(v_task.files) tf where tf->>'name' = v_name) then
        raise exception 'unexpected_file' using errcode = '22023';
      end if;
    end loop;
  end if;

  perform public.practical_enforce_locked_files(v_task, p_files);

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

-- =============================================================================
-- 5. practical_event: blokada dopisywania zdarzeń do oddanej pracy
-- =============================================================================

create or replace function public.practical_event(p_token text, p_type text, p_details jsonb default '{}'::jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_events int;
  v_details jsonb;
begin
  if p_type not in ('start','tab_hidden','focus_lost','fullscreen_exit','large_paste','autosave_error') then
    raise exception 'invalid_event' using errcode = '22023';
  end if;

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

  select count(*) into v_events from practical_events where attempt_id = v_attempt.id;
  if v_events >= 500 then
    return jsonb_build_object('ok', true, 'capped', true,
      'tab_switch_count', v_attempt.tab_switch_count, 'large_paste_count', v_attempt.large_paste_count);
  end if;

  insert into practical_events (attempt_id, type, details) values (v_attempt.id, p_type, v_details);

  if p_type in ('tab_hidden', 'focus_lost', 'fullscreen_exit') then
    update practical_attempts set tab_switch_count = tab_switch_count + 1
    where id = v_attempt.id returning * into v_attempt;
  elsif p_type = 'large_paste' then
    update practical_attempts set large_paste_count = large_paste_count + 1
    where id = v_attempt.id returning * into v_attempt;
  end if;

  return jsonb_build_object('ok', true,
    'tab_switch_count', v_attempt.tab_switch_count,
    'large_paste_count', v_attempt.large_paste_count,
    'should_end', v_attempt.tab_switch_count >= 2);
end;
$$;
revoke all on function public.practical_event(text, text, jsonb) from public;
grant execute on function public.practical_event(text, text, jsonb) to anon, authenticated;

-- =============================================================================
-- 6. practical_submit: status active, walidacja plików, brak teacher_ended od klienta,
--    wymuszenie tab_switch przy tab_switch_count >= 2, ochrona baza.sql
-- =============================================================================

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
  v_name text;
begin
  select * into v_attempt from practical_attempts
  where attempt_token_hash = public.practical_token_hash(p_token) for update;
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;
  if v_attempt.status <> 'in_progress' then
    return jsonb_build_object('ok', true, 'already', true, 'result_token', v_attempt.result_token);
  end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  if v_session.status <> 'active' then
    raise exception 'session_not_active' using errcode = '22023';
  end if;

  -- Klient nie może podszyć się pod 'teacher_ended' (ustawia to wyłącznie practical_finish_session)
  v_reason := case when p_reason in ('completed', 'time_up', 'tab_switch') then p_reason else 'completed' end;

  -- Przekroczony limit zmian kart zawsze oznacza zakończenie przez tab_switch
  if v_attempt.tab_switch_count >= 2 then
    v_reason := 'tab_switch';
  end if;

  -- Po czasie zapisujemy ostatni poprawny autozapis i oznaczamy jako time_up (chyba że tab_switch)
  if v_session.ends_at is not null and now() > v_session.ends_at + interval '30 seconds' then
    if v_reason <> 'tab_switch' then
      v_reason := 'time_up';
    end if;
  elsif p_files is not null then
    if not public.practical_files_valid(p_files) then
      raise exception 'invalid_files' using errcode = '22023';
    end if;

    select * into v_task from practical_tasks where id = v_session.task_id;
    if not v_task.allow_new_files then
      for v_name in select f->>'name' from jsonb_array_elements(p_files) f loop
        if not exists (select 1 from jsonb_array_elements(v_task.files) tf where tf->>'name' = v_name) then
          raise exception 'unexpected_file' using errcode = '22023';
        end if;
      end loop;
    end if;

    perform public.practical_enforce_locked_files(v_task, p_files);
    update practical_attempts set files = p_files where id = v_attempt.id;
  end if;

  update practical_attempts
  set status = 'submitted', submitted_at = now(), ended_reason = v_reason, last_saved_at = now()
  where id = v_attempt.id
  returning * into v_attempt;

  insert into practical_events (attempt_id, type, details)
  values (v_attempt.id, 'submit', jsonb_build_object('reason', v_reason));

  return jsonb_build_object('ok', true, 'result_token', v_attempt.result_token, 'ended_reason', v_reason);
end;
$$;
revoke all on function public.practical_submit(text, jsonb, text) from public;
grant execute on function public.practical_submit(text, jsonb, text) to anon, authenticated;

-- =============================================================================
-- 7. practical_peer_state: przydział cudzej pracy WYŁĄCZNIE po zakończeniu sesji
--    (status = 'finished') oraz wymuszenie wzorcowego baza.sql
-- =============================================================================

create or replace function public.practical_peer_state(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_session practical_sessions%rowtype;
  v_task practical_tasks%rowtype;
  v_review practical_peer_reviews%rowtype;
  v_target practical_attempts%rowtype;
  v_writing int;
begin
  select * into v_attempt from practical_attempts where attempt_token_hash = public.practical_token_hash(p_token);
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;

  select * into v_session from practical_sessions where id = v_attempt.session_id;
  if not v_session.peer_review then
    return jsonb_build_object('status', 'disabled');
  end if;
  if v_attempt.status = 'in_progress' then
    return jsonb_build_object('status', 'not_submitted');
  end if;

  -- Nie ujawniamy cudzych rozwiązań, dopóki egzamin nadal trwa (status <> 'finished')
  if v_session.status <> 'finished' then
    select count(*) into v_writing from practical_attempts a
    where a.session_id = v_session.id and a.id <> v_attempt.id and a.status = 'in_progress';
    return jsonb_build_object('status', 'waiting', 'still_writing', v_writing);
  end if;

  select * into v_review from practical_peer_reviews where reviewer_attempt_id = v_attempt.id;

  if not found then
    perform pg_advisory_xact_lock(hashtext('practical_peer:' || v_session.id::text));

    select * into v_review from practical_peer_reviews where reviewer_attempt_id = v_attempt.id;
    if not found then
      -- najstarsza oddana praca, której nikt jeszcze nie sprawdza
      select a.* into v_target from practical_attempts a
      where a.session_id = v_session.id and a.id <> v_attempt.id and a.status <> 'in_progress'
        and not exists (select 1 from practical_peer_reviews r where r.target_attempt_id = a.id)
      order by a.submitted_at nulls last, a.created_at
      limit 1;

      if not found then
        -- wszystkie mają już przynajmniej jedną ocenę: druga opinia z najmniejszą liczbą ocen
        select a.* into v_target from practical_attempts a
        where a.session_id = v_session.id and a.id <> v_attempt.id and a.status <> 'in_progress'
        order by (select count(*) from practical_peer_reviews r where r.target_attempt_id = a.id),
                 a.submitted_at nulls last, a.created_at
        limit 1;

        if not found then
          return jsonb_build_object('status', 'nothing');
        end if;
      end if;

      insert into practical_peer_reviews (session_id, reviewer_attempt_id, target_attempt_id, code)
      values (v_session.id, v_attempt.id, v_target.id,
              'P-' || upper(substr(md5(v_target.id::text || ':' || v_session.id::text), 1, 4)))
      returning * into v_review;
    end if;
  end if;

  if v_review.submitted_at is not null then
    return jsonb_build_object('status', 'done', 'code', v_review.code);
  end if;

  select * into v_target from practical_attempts where id = v_review.target_attempt_id;
  select * into v_task from practical_tasks where id = v_session.task_id;

  return jsonb_build_object(
    'status', 'assigned',
    'code', v_review.code,
    'task_title', v_task.title,
    'content_md', v_task.content_md,
    'runtime', v_task.runtime,
    'files', public.practical_restore_locked_files(v_task, v_target.files),
    'checklist', public.practical_peer_checklist(v_task)
  );
end;
$$;
revoke all on function public.practical_peer_state(text) from public;
grant execute on function public.practical_peer_state(text) to anon, authenticated;

-- =============================================================================
-- 8. Limity DoS w submit_attempt i diagnostic_grade (multi / matching / gaps)
-- =============================================================================

create or replace function public.submit_attempt(
  p_session_id uuid,
  p_answers jsonb,
  p_ended_reason text default 'completed',
  p_tab_switches int default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_s test_sessions%rowtype;
  v_test tests%rowtype;
  v_keys jsonb;
  v_total int;
  v_score int := 0;
  v_results jsonb := '[]'::jsonb;
  v_answers jsonb := '[]'::jsonb;
  v_given jsonb;
  v_norm jsonb;
  v_key jsonb;
  v_answer text;
  v_type text;
  v_ok boolean;
  v_duration int;
  v_reason text;
  v_switches int;
  v_bad int;
  i int;
begin
  select * into v_s from test_sessions where id = p_session_id for update;
  if not found or v_s.started_at is null then
    raise exception 'session_invalid' using errcode = '22023';
  end if;
  if v_s.submitted_at is not null then
    raise exception 'duplicate_attempt' using errcode = '23505';
  end if;

  select * into v_test from tests where id = v_s.test_id;
  select answers into v_keys from test_keys where test_id = v_s.test_id;
  if v_test.id is null or v_keys is null then
    raise exception 'test_not_found' using errcode = 'P0002';
  end if;

  if now() > v_s.started_at + make_interval(secs => v_test.time_limit + 300) then
    raise exception 'session_expired' using errcode = '22023';
  end if;

  v_reason := case when p_ended_reason in ('completed', 'time_up', 'tab_switch') then p_ended_reason else 'completed' end;
  v_switches := least(greatest(coalesce(p_tab_switches, 0), 0), 1000);
  if v_reason = 'tab_switch' and v_switches < 1 then
    v_switches := 1;
  end if;

  v_total := jsonb_array_length(v_test.questions);
  if p_answers is null or jsonb_typeof(p_answers) <> 'array'
     or jsonb_array_length(p_answers) > v_total then
    raise exception 'invalid_answers' using errcode = '22023';
  end if;

  for i in 0 .. v_total - 1 loop
    v_given := p_answers -> i;
    v_key := v_keys -> i;
    v_type := (v_test.questions -> i) ->> 'type';

    if v_type = 'matching' then
      if v_given is null or jsonb_typeof(v_given) <> 'array'
         or jsonb_array_length(v_key) > 40
         or jsonb_array_length(v_given) <> jsonb_array_length(v_key) then
        v_ok := false;
      else
        select count(*) into v_bad
        from generate_series(0, jsonb_array_length(v_key) - 1) as g(j)
        where jsonb_typeof(v_given -> g.j) is distinct from 'string'
           or public.normalize_answer(left(v_given ->> g.j, 200)) is distinct from public.normalize_answer(v_key ->> g.j)
           or public.normalize_answer(v_key ->> g.j) = '';
        v_ok := v_bad = 0;
      end if;

    elsif v_type = 'multi' then
      if v_given is null or jsonb_typeof(v_given) <> 'array'
         or jsonb_array_length(v_given) = 0
         or jsonb_array_length(v_given) > 40
         or exists (select 1 from jsonb_array_elements(v_given) e where jsonb_typeof(e) <> 'string') then
        v_ok := false;
      else
        select count(*) into v_bad from (
          (select public.normalize_answer(left(g, 200)) from jsonb_array_elements_text(v_given) as g
           except
           select public.normalize_answer(k) from jsonb_array_elements_text(v_key) as k)
          union all
          (select public.normalize_answer(k) from jsonb_array_elements_text(v_key) as k
           except
           select public.normalize_answer(left(g, 200)) from jsonb_array_elements_text(v_given) as g)
        ) roznica;
        v_ok := v_bad = 0;
      end if;

    elsif v_type = 'gaps' then
      if v_given is null or jsonb_typeof(v_given) <> 'array'
         or jsonb_array_length(v_key) > 40
         or jsonb_array_length(v_given) <> jsonb_array_length(v_key) then
        v_ok := false;
      else
        select count(*) into v_bad
        from generate_series(0, jsonb_array_length(v_key) - 1) as g(j)
        where jsonb_typeof(v_given -> g.j) is distinct from 'string'
           or public.normalize_answer(left(v_given ->> g.j, 200)) = ''
           or not exists (
                select 1 from jsonb_array_elements_text(v_key -> g.j) as kv
                where public.normalize_answer(kv) = public.normalize_answer(left(v_given ->> g.j, 200))
              );
        v_ok := v_bad = 0;
      end if;

    else
      v_answer := case when jsonb_typeof(v_given) = 'string' then left(p_answers ->> i, 500) else null end;
      v_ok := v_answer is not null
        and public.normalize_answer(v_answer) <> ''
        and exists (
          select 1 from jsonb_array_elements_text(v_key) as k
          where public.normalize_answer(k) = public.normalize_answer(v_answer)
        );
    end if;

    if v_type in ('matching', 'gaps', 'multi') then
      if v_given is null or jsonb_typeof(v_given) <> 'array' or jsonb_array_length(v_given) > 40 then
        v_norm := 'null'::jsonb;
      else
        select coalesce(jsonb_agg(left(e, 200) order by ord), '[]'::jsonb)
        into v_norm
        from jsonb_array_elements_text(v_given) with ordinality as t(e, ord);
      end if;
    else
      v_answer := case when jsonb_typeof(v_given) = 'string' then left(p_answers ->> i, 500) else null end;
      v_norm := case when v_answer is null then 'null'::jsonb else to_jsonb(v_answer) end;
    end if;

    if v_ok then v_score := v_score + 1; end if;
    v_results := v_results || to_jsonb(v_ok);
    v_answers := v_answers || jsonb_build_array(v_norm);
  end loop;

  if length(v_answers::text) > 60000 then
    v_answers := null;
  end if;

  v_duration := least(greatest(extract(epoch from now() - v_s.started_at)::int, 0), v_test.time_limit);

  insert into attempts (test_id, test_title, student_name, score, total, duration_sec,
                        ended_reason, tab_switch_count, answers, results)
  values (v_test.id, v_test.title, v_s.student_name, v_score, v_total, v_duration,
          v_reason, v_switches, v_answers, v_results);

  update test_sessions set submitted_at = now() where id = p_session_id;

  return jsonb_build_object(
    'score', v_score,
    'total', v_total,
    'results', v_results,
    'duration_sec', v_duration,
    'ended_reason', v_reason,
    'tab_switch_count', v_switches
  );
end;
$$;
revoke all on function public.submit_attempt(uuid, jsonb, text, int) from public;
grant execute on function public.submit_attempt(uuid, jsonb, text, int) to anon, authenticated;

create or replace function public.diagnostic_grade(p_type text, p_key jsonb, p_given jsonb)
returns boolean
language plpgsql
immutable
set search_path = public
as $$
declare
  v_bad int;
  v_answer text;
begin
  if p_key is null or jsonb_typeof(p_key) <> 'array' then return false; end if;

  if p_type = 'matching' then
    if p_given is null or jsonb_typeof(p_given) <> 'array'
       or jsonb_array_length(p_key) > 40
       or jsonb_array_length(p_given) <> jsonb_array_length(p_key) then
      return false;
    end if;
    select count(*) into v_bad
    from generate_series(0, jsonb_array_length(p_key) - 1) as g(j)
    where jsonb_typeof(p_given -> g.j) is distinct from 'string'
       or public.normalize_answer(left(p_given ->> g.j, 200)) is distinct from public.normalize_answer(p_key ->> g.j)
       or public.normalize_answer(p_key ->> g.j) = '';
    return v_bad = 0;

  elsif p_type = 'multi' then
    if p_given is null or jsonb_typeof(p_given) <> 'array'
       or jsonb_array_length(p_given) = 0
       or jsonb_array_length(p_given) > 40 then
      return false;
    end if;
    if exists (select 1 from jsonb_array_elements(p_given) e where jsonb_typeof(e) <> 'string') then
      return false;
    end if;
    select count(*) into v_bad from (
      (select public.normalize_answer(left(g, 200)) from jsonb_array_elements_text(p_given) as g
       except
       select public.normalize_answer(k) from jsonb_array_elements_text(p_key) as k)
      union all
      (select public.normalize_answer(k) from jsonb_array_elements_text(p_key) as k
       except
       select public.normalize_answer(left(g, 200)) from jsonb_array_elements_text(p_given) as g)
    ) roznica;
    return v_bad = 0;

  elsif p_type = 'gaps' then
    if p_given is null or jsonb_typeof(p_given) <> 'array'
       or jsonb_array_length(p_key) > 40
       or jsonb_array_length(p_given) <> jsonb_array_length(p_key) then
      return false;
    end if;
    select count(*) into v_bad
    from generate_series(0, jsonb_array_length(p_key) - 1) as g(j)
    where jsonb_typeof(p_given -> g.j) is distinct from 'string'
       or public.normalize_answer(left(p_given ->> g.j, 200)) = ''
       or not exists (
            select 1 from jsonb_array_elements_text(p_key -> g.j) as kv
            where public.normalize_answer(kv) = public.normalize_answer(left(p_given ->> g.j, 200))
          );
    return v_bad = 0;

  else
    if p_given is null or jsonb_typeof(p_given) <> 'string' then return false; end if;
    v_answer := left(p_given #>> '{}', 500);
    return public.normalize_answer(v_answer) <> ''
      and exists (
        select 1 from jsonb_array_elements_text(p_key) as k
        where public.normalize_answer(k) = public.normalize_answer(v_answer)
      );
  end if;
end;
$$;
revoke all on function public.diagnostic_grade(text, jsonb, jsonb) from public, anon, authenticated;

-- =============================================================================
-- 9. begin_session: skrócenie okna na start zegara z 3 godzin do 5 minut
-- =============================================================================

create or replace function public.begin_session(p_session_id uuid, p_student_name text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text := public.clean_student_name(p_student_name);
  v_s test_sessions%rowtype;
begin
  select * into v_s from test_sessions where id = p_session_id for update;
  if not found or v_s.created_at < now() - interval '5 minutes' then
    raise exception 'session_invalid' using errcode = '22023';
  end if;
  if v_s.started_at is not null then
    raise exception 'session_used' using errcode = '22023';
  end if;

  update test_sessions set student_name = v_name, started_at = now() where id = p_session_id;
  return jsonb_build_object('ok', true, 'student_name', v_name);
end;
$$;
revoke all on function public.begin_session(uuid, text) from public;
grant execute on function public.begin_session(uuid, text) to anon, authenticated;
