-- =============================================================================
-- 046_praktyka_ocena_kolezenska.sql — ocenianie koleżeńskie w części praktycznej
--
-- Uruchom po 037_praktyka_react.sql.
--
-- Po oddaniu pracy uczeń trafia do poczekalni i dostaje do sprawdzenia pracę
-- innego ucznia z tej samej sesji. Sprawdza ją według listy z zadania: kryteria
-- ręczne i nazwy testów automatycznych (bez ich parametrów) — przy każdej pozycji
-- „spełnia / nie spełnia”, do tego komentarz.
--
-- Zasady (ustalone z użytkownikiem):
--   * ocena koleżeńska NIE wpływa na wynik pracy — to osobny zapis, który widzi
--     tylko nauczyciel;
--   * sprawdzający nie widzi imienia autora, tylko kod pracy (np. P-3F2A);
--   * włącza ją nauczyciel przy sesji (practical_sessions.peer_review).
--
-- Przydział: każdy oceniający dostaje dokładnie jedną pracę. Najpierw najstarsza
-- oddana praca, której nikt jeszcze nie sprawdza. Gdy takiej nie ma, a ktoś jeszcze
-- pisze — uczeń czeka. Gdy nikt już nie pisze — dostaje pracę z najmniejszą liczbą
-- ocen (druga opinia), żeby ostatni oddający nie czekał w nieskończoność.
-- Przydział jest szeregowany blokadą na sesję, więc dwie osoby naraz nie dostaną
-- tej samej „wolnej” pracy.
--
-- Uczeń nie ma dostępu do tabeli — wyłącznie przez funkcje autoryzowane tokenem
-- podejścia (tym samym, którym pisał pracę).
-- =============================================================================

do $$
begin
  if to_regclass('public.practical_attempts') is null then
    raise exception 'Brakuje migracji 006_practical.sql — uruchom ją przed 046.';
  end if;
end $$;

-- -----------------------------------------------------------------------------
-- 1. Włącznik przy sesji
-- -----------------------------------------------------------------------------

alter table practical_sessions add column if not exists peer_review boolean not null default false;

-- -----------------------------------------------------------------------------
-- 2. Walidacja odpowiedzi: [{"id","kind":"criterion"|"test","met":bool}]
-- -----------------------------------------------------------------------------

create or replace function public.practical_peer_checks_valid(p_checks jsonb)
returns boolean
language plpgsql
immutable
set search_path = public
as $$
declare
  item jsonb;
begin
  if p_checks is null or jsonb_typeof(p_checks) <> 'array' then return false; end if;
  if jsonb_array_length(p_checks) > 80 then return false; end if;
  for item in select * from jsonb_array_elements(p_checks) loop
    if jsonb_typeof(item) <> 'object' then return false; end if;
    if char_length(coalesce(item->>'id', '')) not between 1 and 40 then return false; end if;
    if coalesce(item->>'kind', '') not in ('criterion', 'test') then return false; end if;
    if jsonb_typeof(item->'met') is distinct from 'boolean' then return false; end if;
  end loop;
  return true;
end;
$$;

-- -----------------------------------------------------------------------------
-- 3. Tabela
-- -----------------------------------------------------------------------------

create table if not exists practical_peer_reviews (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references practical_sessions(id) on delete cascade,
  reviewer_attempt_id uuid not null references practical_attempts(id) on delete cascade,
  target_attempt_id uuid not null references practical_attempts(id) on delete cascade,
  -- kod pracy widoczny dla sprawdzającego zamiast imienia autora
  code text not null check (code ~ '^P-[0-9A-F]{4}$'),
  checks jsonb not null default '[]'::jsonb check (public.practical_peer_checks_valid(checks)),
  comment text not null default '' check (char_length(comment) <= 1000),
  assigned_at timestamptz not null default now(),
  submitted_at timestamptz,
  constraint practical_peer_reviews_not_self check (reviewer_attempt_id <> target_attempt_id)
);

-- jeden oceniający = jedna praca do sprawdzenia
create unique index if not exists practical_peer_reviews_reviewer_idx on practical_peer_reviews (reviewer_attempt_id);
create index if not exists practical_peer_reviews_target_idx on practical_peer_reviews (target_attempt_id);
create index if not exists practical_peer_reviews_session_idx on practical_peer_reviews (session_id);

alter table practical_peer_reviews enable row level security;

drop policy if exists "admin all practical_peer_reviews" on practical_peer_reviews;
create policy "admin all practical_peer_reviews" on practical_peer_reviews for all
  using (public.is_admin()) with check (public.is_admin());

revoke all on practical_peer_reviews from anon;

do $$
begin
  alter publication supabase_realtime add table practical_peer_reviews;
exception when duplicate_object then null;
end $$;

-- -----------------------------------------------------------------------------
-- 4. Lista do sprawdzenia: kryteria ręczne, potem testy (tylko nazwy)
-- -----------------------------------------------------------------------------

create or replace function public.practical_peer_checklist(p_task practical_tasks)
returns jsonb
language sql
immutable
set search_path = public
as $$
  select coalesce((
    select jsonb_agg(x.item order by x.grp, x.ord)
    from (
      select 1 as grp, c.ord, jsonb_build_object(
               'id', c.v->>'id', 'kind', 'criterion',
               'name', c.v->>'name', 'description', coalesce(c.v->>'description', '')) as item
      from jsonb_array_elements(p_task.manual_criteria) with ordinality as c(v, ord)
      union all
      select 2, t.ord, jsonb_build_object(
               'id', t.v->>'id', 'kind', 'test',
               'name', t.v->>'name', 'description', '')
      from jsonb_array_elements(p_task.auto_tests) with ordinality as t(v, ord)
    ) x
  ), '[]'::jsonb);
$$;

-- -----------------------------------------------------------------------------
-- 5. Stan oceniania dla ucznia (z przydziałem pracy)
-- -----------------------------------------------------------------------------
-- Zwraca jeden ze stanów:
--   disabled       — sesja bez oceniania koleżeńskiego
--   not_submitted  — uczeń jeszcze pisze (najpierw oddaje swoją pracę)
--   waiting        — nie ma jeszcze wolnej pracy, ktoś inny jeszcze pisze
--   nothing        — w sesji nie ma żadnej innej oddanej pracy i nikt już nie pisze
--   assigned       — praca do sprawdzenia (pliki, arkusz, lista pozycji)
--   done           — ocena wysłana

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

  select * into v_review from practical_peer_reviews where reviewer_attempt_id = v_attempt.id;

  if not found then
    -- przydział szeregowany w obrębie sesji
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
        select count(*) into v_writing from practical_attempts a
        where a.session_id = v_session.id and a.id <> v_attempt.id and a.status = 'in_progress';

        if v_writing > 0 and v_session.status <> 'finished' then
          return jsonb_build_object('status', 'waiting', 'still_writing', v_writing);
        end if;

        -- nikt już nie pisze: druga opinia o pracy z najmniejszą liczbą ocen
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

  -- celowo BEZ imienia autora, tokenów, wyników automatu i oceny nauczyciela
  return jsonb_build_object(
    'status', 'assigned',
    'code', v_review.code,
    'task_title', v_task.title,
    'content_md', v_task.content_md,
    'runtime', v_task.runtime,
    'files', v_target.files,
    'checklist', public.practical_peer_checklist(v_task)
  );
end;
$$;

-- -----------------------------------------------------------------------------
-- 6. Wysłanie oceny
-- -----------------------------------------------------------------------------

create or replace function public.practical_peer_submit(p_token text, p_checks jsonb, p_comment text default '')
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_attempt practical_attempts%rowtype;
  v_review practical_peer_reviews%rowtype;
  v_task practical_tasks%rowtype;
  v_expected jsonb;
  v_comment text := btrim(coalesce(p_comment, ''));
  v_missing int;
  v_extra int;
begin
  select * into v_attempt from practical_attempts where attempt_token_hash = public.practical_token_hash(p_token);
  if not found then
    raise exception 'attempt_invalid' using errcode = '22023';
  end if;

  select * into v_review from practical_peer_reviews where reviewer_attempt_id = v_attempt.id for update;
  if not found then
    raise exception 'peer_not_assigned' using errcode = '22023';
  end if;
  if v_review.submitted_at is not null then
    return jsonb_build_object('ok', true, 'already', true);
  end if;

  if not public.practical_peer_checks_valid(p_checks) then
    raise exception 'invalid_checks' using errcode = '22023';
  end if;
  if char_length(v_comment) > 1000 then
    raise exception 'comment_too_long' using errcode = '22023';
  end if;

  select t.* into v_task from practical_tasks t
  join practical_sessions s on s.task_id = t.id
  where s.id = v_review.session_id;
  v_expected := public.practical_peer_checklist(v_task);

  -- każda pozycja z listy dokładnie raz, nic spoza listy
  select count(*) into v_missing from jsonb_array_elements(v_expected) e
  where (select count(*) from jsonb_array_elements(p_checks) c
         where c->>'id' = e->>'id' and c->>'kind' = e->>'kind') <> 1;
  select count(*) into v_extra from jsonb_array_elements(p_checks) c
  where not exists (select 1 from jsonb_array_elements(v_expected) e
                    where e->>'id' = c->>'id' and e->>'kind' = c->>'kind');
  if v_missing > 0 or v_extra > 0 then
    raise exception 'invalid_checks' using errcode = '22023';
  end if;

  update practical_peer_reviews
  set checks = (select jsonb_agg(jsonb_build_object('id', c->>'id', 'kind', c->>'kind', 'met', (c->>'met')::boolean))
                from jsonb_array_elements(p_checks) c),
      comment = v_comment,
      submitted_at = now()
  where id = v_review.id;

  return jsonb_build_object('ok', true);
end;
$$;

-- -----------------------------------------------------------------------------
-- 7. Uprawnienia do funkcji
-- -----------------------------------------------------------------------------
-- Pomocnicze funkcje nie są potrzebne uczniowi bezpośrednio — wywołują je funkcje
-- SECURITY DEFINER. Nauczyciel (authenticated) zachowuje dostęp, bo CHECK na
-- tabeli liczy się z jego uprawnieniami przy edycji z panelu.

revoke all on function public.practical_peer_checks_valid(jsonb) from public, anon;
grant execute on function public.practical_peer_checks_valid(jsonb) to authenticated;
revoke all on function public.practical_peer_checklist(practical_tasks) from public, anon;
grant execute on function public.practical_peer_checklist(practical_tasks) to authenticated;

revoke all on function public.practical_peer_state(text) from public;
grant execute on function public.practical_peer_state(text) to anon, authenticated;
revoke all on function public.practical_peer_submit(text, jsonb, text) from public;
grant execute on function public.practical_peer_submit(text, jsonb, text) to anon, authenticated;
