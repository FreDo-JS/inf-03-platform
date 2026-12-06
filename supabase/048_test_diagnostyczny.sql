-- =============================================================================
-- 048_test_diagnostyczny.sql — test diagnostyczny w zakładce Teoria
-- =============================================================================
-- Ustalenia z nauczycielem:
--   * test jest dostępny swobodnie, w każdej chwili, bez PIN-u i bez limitu podejść
--     (to narzędzie do nauki, nie sprawdzian);
--   * uczeń podaje imię i klasę, a wynik z rozbiciem na działy trafia do panelu
--     nauczyciela (kto czego nie umie);
--   * po oddaniu uczeń od razu widzi poprawne odpowiedzi i wyjaśnienia — dlatego
--     liczy się przede wszystkim PIERWSZE podejście (panel je oznacza).
--
-- Treść testu (pytania, klucz, dział i podtemat przy każdym pytaniu) wgrywa osobny,
-- generowany plik 049 — ta migracja zakłada tylko tabele i funkcje.
--
-- Bezpieczeństwo jak w całym projekcie: uczeń nie ma dostępu do tabel, tylko do dwóch
-- funkcji SECURITY DEFINER; ocenę i rozbicie na działy liczy serwer.

-- -----------------------------------------------------------------------------
-- 1. Ocena jednej odpowiedzi — ta sama logika co w submit_attempt (031)
-- -----------------------------------------------------------------------------
-- Gałęzie przepisane z submit_attempt bez zmian w zasadach: zero-jedynkowo,
-- porównanie przez normalize_answer(). Nawiasy w różnicy symetrycznej przy `multi`
-- są KONIECZNE (zob. CLAUDE.md, „Pytania wielokrotnego wyboru”).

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
       or jsonb_array_length(p_given) <> jsonb_array_length(p_key) then
      return false;
    end if;
    select count(*) into v_bad
    from generate_series(0, jsonb_array_length(p_key) - 1) as g(j)
    where jsonb_typeof(p_given -> g.j) is distinct from 'string'
       or public.normalize_answer(p_given ->> g.j) is distinct from public.normalize_answer(p_key ->> g.j)
       or public.normalize_answer(p_key ->> g.j) = '';
    return v_bad = 0;

  elsif p_type = 'multi' then
    if p_given is null or jsonb_typeof(p_given) <> 'array' or jsonb_array_length(p_given) = 0 then
      return false;
    end if;
    if exists (select 1 from jsonb_array_elements(p_given) e where jsonb_typeof(e) <> 'string') then
      return false;
    end if;
    select count(*) into v_bad from (
      (select public.normalize_answer(g) from jsonb_array_elements_text(p_given) as g
       except
       select public.normalize_answer(k) from jsonb_array_elements_text(p_key) as k)
      union all
      (select public.normalize_answer(k) from jsonb_array_elements_text(p_key) as k
       except
       select public.normalize_answer(g) from jsonb_array_elements_text(p_given) as g)
    ) roznica;
    return v_bad = 0;

  elsif p_type = 'gaps' then
    if p_given is null or jsonb_typeof(p_given) <> 'array'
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

  else -- closed / select / input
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

-- -----------------------------------------------------------------------------
-- 2. Walidacja całego testu: działy, klucz i metadane zgodne z pytaniami
-- -----------------------------------------------------------------------------

create or replace function public.diagnostic_test_valid(p_sections jsonb, p_questions jsonb, p_keys jsonb, p_meta jsonb)
returns boolean
language plpgsql
immutable
set search_path = public
as $$
declare
  n int;
  i int;
  j int;
  q jsonb;
  k jsonb;
  m jsonb;
  s jsonb;
  v_ids text[] := '{}';
  v_cnt int;
begin
  if p_sections is null or jsonb_typeof(p_sections) <> 'array' then return false; end if;
  if jsonb_array_length(p_sections) not between 1 and 30 then return false; end if;
  for s in select * from jsonb_array_elements(p_sections) loop
    if jsonb_typeof(s) <> 'object' then return false; end if;
    if coalesce(s->>'id', '') !~ '^[a-z0-9-]{1,40}$' then return false; end if;
    if jsonb_typeof(s->'title') is distinct from 'string' or char_length(btrim(s->>'title')) not between 1 and 120 then
      return false;
    end if;
    if (s->>'id') = any(v_ids) then return false; end if;
    v_ids := v_ids || (s->>'id');
  end loop;

  if not public.questions_valid(p_questions) then return false; end if;
  n := jsonb_array_length(p_questions);
  if p_keys is null or jsonb_typeof(p_keys) <> 'array' or jsonb_array_length(p_keys) <> n then return false; end if;
  if p_meta is null or jsonb_typeof(p_meta) <> 'array' or jsonb_array_length(p_meta) <> n then return false; end if;

  for i in 0 .. n - 1 loop
    q := p_questions -> i;
    k := p_keys -> i;
    m := p_meta -> i;

    -- metadane: dział z listy, podtemat mapy, wyjaśnienie dla ucznia
    if jsonb_typeof(m) <> 'object' then return false; end if;
    if not ((m->>'dzial') = any(v_ids)) then return false; end if;
    if coalesce(m->>'podtemat', '') !~ '^[a-z0-9-]{1,80}$' then return false; end if;
    if jsonb_typeof(m->'wyjasnienie') is distinct from 'string'
       or char_length(btrim(m->>'wyjasnienie')) not between 1 and 600 then
      return false;
    end if;

    -- kod pod treścią pytania zamkniętego (tylko tekst, renderowany w <pre>)
    if q ? 'code' and q->>'type' <> 'gaps' then
      if q->>'type' <> 'closed' or jsonb_typeof(q->'code') <> 'string'
         or char_length(q->>'code') not between 1 and 2000 then
        return false;
      end if;
    end if;

    if jsonb_typeof(k) <> 'array' then return false; end if;

    if q->>'type' = 'matching' then
      if jsonb_array_length(k) <> jsonb_array_length(q->'left') then return false; end if;
      select count(*) into v_cnt
      from (select btrim(kv.value) from jsonb_array_elements_text(k) as kv(value)
            except all
            select btrim(rv.value) from jsonb_array_elements_text(q->'right') as rv(value)) d;
      if v_cnt <> 0 then return false; end if;

    elsif q->>'type' = 'gaps' then
      if jsonb_array_length(k) <> public.gaps_count(q->>'code') then return false; end if;
      for j in 0 .. jsonb_array_length(k) - 1 loop
        if jsonb_typeof(k -> j) <> 'array' or jsonb_array_length(k -> j) not between 1 and 5 then return false; end if;
        if exists (select 1 from jsonb_array_elements(k -> j) e
                   where jsonb_typeof(e) <> 'string' or char_length(btrim(e #>> '{}')) not between 1 and 100) then
          return false;
        end if;
      end loop;

    else
      if jsonb_array_length(k) not between 1 and 10 then return false; end if;
      if exists (select 1 from jsonb_array_elements(k) e
                 where jsonb_typeof(e) <> 'string' or char_length(btrim(e #>> '{}')) not between 1 and 200) then
        return false;
      end if;
      if q->>'type' in ('closed', 'select') then
        if jsonb_array_length(k) <> 1 or not ((q->'options') @> jsonb_build_array(k->>0)) then return false; end if;
      elsif q->>'type' = 'multi' then
        if jsonb_array_length(k) >= jsonb_array_length(q->'options') then return false; end if;
        if not (q->'options') @> k then return false; end if;
        select count(distinct btrim(kv)) into v_cnt from jsonb_array_elements_text(k) as kv;
        if v_cnt <> jsonb_array_length(k) then return false; end if;
      end if;
    end if;
  end loop;

  -- każdy dział z listy ma co najmniej jedno pytanie (inaczej rozbicie pokazywałoby 0/0)
  if exists (select 1 from unnest(v_ids) d
             where not exists (select 1 from jsonb_array_elements(p_meta) mm where mm->>'dzial' = d)) then
    return false;
  end if;

  return true;
end;
$$;

-- -----------------------------------------------------------------------------
-- 3. Tabele
-- -----------------------------------------------------------------------------

create table if not exists public.diagnostic_tests (
  id text primary key check (id ~ '^[a-z0-9-]{1,40}$'),
  qualification text not null check (qualification in ('inf03', 'inf04')),
  title text not null check (char_length(btrim(title)) between 1 and 120),
  sections jsonb not null,
  questions jsonb not null,
  keys jsonb not null,
  meta jsonb not null,
  updated_at timestamptz not null default now(),
  constraint diagnostic_tests_valid check (public.diagnostic_test_valid(sections, questions, keys, meta))
);

create table if not exists public.diagnostic_attempts (
  id uuid primary key default gen_random_uuid(),
  test_id text not null references public.diagnostic_tests(id) on delete cascade,
  student_name text not null check (char_length(student_name) between 1 and 40),
  class_name text not null references public.classes(name),
  score int not null check (score >= 0),
  total int not null check (total between 1 and 100 and score <= total),
  -- rozbicie na działy policzone przy oddaniu: [{id, title, score, total}] — zostaje poprawne,
  -- nawet gdy treść testu zmieni się później
  breakdown jsonb not null check (jsonb_typeof(breakdown) = 'array'),
  results jsonb not null check (jsonb_typeof(results) = 'array'),
  answers jsonb,
  duration_sec int not null check (duration_sec between 0 and 86400),
  -- skrót adresu klienta: tylko do limitu podejść, nie do identyfikacji
  ip_hash text not null check (ip_hash ~ '^[0-9a-f]{64}$'),
  created_at timestamptz not null default now()
);

create index if not exists diagnostic_attempts_test_created on public.diagnostic_attempts (test_id, created_at desc);
create index if not exists diagnostic_attempts_ip_created on public.diagnostic_attempts (ip_hash, created_at);

alter table public.diagnostic_tests enable row level security;
alter table public.diagnostic_attempts enable row level security;

-- Uczeń nie czyta żadnej z tabel wprost (klucz odpowiedzi!) — tylko przez funkcje niżej.
drop policy if exists "admin read diagnostic_tests" on public.diagnostic_tests;
create policy "admin read diagnostic_tests" on public.diagnostic_tests
  for select using (public.is_admin());

drop policy if exists "admin read diagnostic_attempts" on public.diagnostic_attempts;
create policy "admin read diagnostic_attempts" on public.diagnostic_attempts
  for select using (public.is_admin());

drop policy if exists "admin delete diagnostic_attempts" on public.diagnostic_attempts;
create policy "admin delete diagnostic_attempts" on public.diagnostic_attempts
  for delete using (public.is_admin());

revoke insert, update on public.diagnostic_attempts from anon, authenticated;
revoke insert, update, delete on public.diagnostic_tests from anon, authenticated;

-- -----------------------------------------------------------------------------
-- 4. Funkcje ucznia
-- -----------------------------------------------------------------------------

-- Pytania bez klucza i bez wyjaśnień; przy każdym dział i podtemat (do rozbicia wyniku).
create or replace function public.diagnostic_get(p_test text)
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'id', t.id,
    'title', t.title,
    'qualification', t.qualification,
    'sections', t.sections,
    'questions', t.questions,
    'meta', (select coalesce(jsonb_agg(jsonb_build_object('dzial', m->>'dzial', 'podtemat', m->>'podtemat') order by ord), '[]'::jsonb)
             from jsonb_array_elements(t.meta) with ordinality as x(m, ord))
  )
  from diagnostic_tests t
  where t.id = p_test;
$$;

-- Oddanie testu: ocena po stronie serwera, zapis dla nauczyciela, a uczniowi —
-- wynik, rozbicie na działy, poprawne odpowiedzi i wyjaśnienia.
create or replace function public.diagnostic_submit(
  p_test text,
  p_name text,
  p_class text,
  p_answers jsonb,
  p_duration_sec int default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_t diagnostic_tests%rowtype;
  v_name text := public.clean_student_name(p_name);
  v_ip text := encode(sha256(convert_to(public.client_ip(), 'UTF8')), 'hex');
  v_total int;
  v_score int := 0;
  v_results jsonb := '[]'::jsonb;
  v_answers jsonb := '[]'::jsonb;
  v_given jsonb;
  v_norm jsonb;
  v_type text;
  v_ok boolean;
  v_breakdown jsonb;
  v_id uuid;
  i int;
begin
  select * into v_t from diagnostic_tests where id = p_test;
  if not found then
    raise exception 'test_not_found' using errcode = 'P0002';
  end if;

  if not exists (select 1 from classes where name = p_class and qualification = v_t.qualification) then
    raise exception 'invalid_class' using errcode = '22023';
  end if;

  v_total := jsonb_array_length(v_t.questions);
  if p_answers is null or jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) > v_total then
    raise exception 'invalid_answers' using errcode = '22023';
  end if;

  -- Limity: ta sama osoba z tej samej klasy najwyżej raz na minutę, a z jednego adresu
  -- (cała pracownia wychodzi zwykle jednym adresem) najwyżej 120 podejść na 10 minut.
  if exists (select 1 from diagnostic_attempts
             where test_id = v_t.id and class_name = p_class and lower(student_name) = lower(v_name)
               and created_at > now() - interval '1 minute')
     or (select count(*) from diagnostic_attempts
         where ip_hash = v_ip and created_at > now() - interval '10 minutes') >= 120 then
    raise exception 'rate_limited' using errcode = '22023';
  end if;

  for i in 0 .. v_total - 1 loop
    v_given := p_answers -> i;
    v_type := (v_t.questions -> i) ->> 'type';
    v_ok := public.diagnostic_grade(v_type, v_t.keys -> i, v_given);

    -- zapis odpowiedzi do podglądu w panelu: napis albo tablica, przycięte
    if v_given is not null and jsonb_typeof(v_given) = 'array' and jsonb_array_length(v_given) <= 40 then
      select coalesce(jsonb_agg(case when jsonb_typeof(e) = 'string' then to_jsonb(left(e #>> '{}', 200)) else 'null'::jsonb end
                                order by ord), '[]'::jsonb)
      into v_norm
      from jsonb_array_elements(v_given) with ordinality as t(e, ord);
    elsif v_given is not null and jsonb_typeof(v_given) = 'string' then
      v_norm := to_jsonb(left(v_given #>> '{}', 500));
    else
      v_norm := 'null'::jsonb;
    end if;

    if v_ok then v_score := v_score + 1; end if;
    v_results := v_results || to_jsonb(v_ok);
    v_answers := v_answers || jsonb_build_array(v_norm);
  end loop;

  if length(v_answers::text) > 60000 then
    v_answers := null;
  end if;

  -- rozbicie na działy w kolejności z listy działów
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', s->>'id',
           'title', s->>'title',
           'score', (select count(*) from jsonb_array_elements(v_t.meta) with ordinality as mm(m, ord)
                     where mm.m->>'dzial' = s->>'id' and (v_results -> (mm.ord::int - 1)) = 'true'::jsonb),
           'total', (select count(*) from jsonb_array_elements(v_t.meta) as mm(m) where mm.m->>'dzial' = s->>'id')
         ) order by so), '[]'::jsonb)
  into v_breakdown
  from jsonb_array_elements(v_t.sections) with ordinality as ss(s, so);

  insert into diagnostic_attempts (test_id, student_name, class_name, score, total, breakdown, results, answers,
                                   duration_sec, ip_hash)
  values (v_t.id, v_name, p_class, v_score, v_total, v_breakdown, v_results, v_answers,
          least(greatest(coalesce(p_duration_sec, 0), 0), 86400), v_ip)
  returning id into v_id;

  return jsonb_build_object(
    'id', v_id,
    'score', v_score,
    'total', v_total,
    'results', v_results,
    'breakdown', v_breakdown,
    'keys', v_t.keys,
    'explanations', (select coalesce(jsonb_agg(m->>'wyjasnienie' order by ord), '[]'::jsonb)
                     from jsonb_array_elements(v_t.meta) with ordinality as x(m, ord))
  );
end;
$$;

-- Pomocnicze funkcje nie są dla nikogo z zewnątrz: liczą się wewnątrz funkcji ucznia
-- i w CHECK-u tabeli (wgrywanie treści idzie z SQL Editora jako właściciel).
revoke all on function public.diagnostic_grade(text, jsonb, jsonb) from public, anon, authenticated;
revoke all on function public.diagnostic_test_valid(jsonb, jsonb, jsonb, jsonb) from public, anon, authenticated;

revoke all on function public.diagnostic_get(text) from public;
grant execute on function public.diagnostic_get(text) to anon, authenticated;
revoke all on function public.diagnostic_submit(text, text, text, jsonb, int) from public;
grant execute on function public.diagnostic_submit(text, text, text, jsonb, int) to anon, authenticated;
