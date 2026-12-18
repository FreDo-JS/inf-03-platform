-- =============================================================================
-- 053_praktyka_sql.sql — moduł Praktyka w trybie SQL (INF.03)
--
-- Uruchom po 037_praktyka_react.sql (oraz 047_praktyka_zero_jedynkowo.sql).
--
-- Trzy zmiany w warstwie zadania:
--   1. pliki `.sql` — baza startowa (np. baza.sql) i kwerendy ucznia
--   2. `practical_tasks.runtime` — dopuszcza trzeci tryb: 'sql'
--   3. dwa nowe typy testów automatycznych:
--      - `sql_query_result` — porównuje wynik zapytania ucznia z wynikiem
--        zapytania wzorcowego na świeżej kopii bazy startowej
--      - `sql_db_state`     — wykonuje skrypt ucznia (INSERT/UPDATE/DELETE/DDL),
--        a następnie sprawdza stan bazy zapytaniem weryfikującym
--
-- Bezpieczeństwo:
--   - `expectedSql` i `checkSql` leżą wewnątrz `auto_tests`, więc w trybie
--     egzaminacyjnym `practical_task_public` nadal nie wydaje ich uczniowi.
--   - Silnik wykonania jest odseparowany od formatu zadania: dziś działa
--     w przeglądarce (Web Worker + SQLite WASM z dialektem MySQL), a na VPS
--     z Dockerem można w przyszłości podpiąć kontener MariaDB bez zmian w bazie.
-- =============================================================================

do $$
begin
  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'practical_tasks' and column_name = 'runtime'
  ) then
    raise exception 'Brakuje migracji 037_praktyka_react.sql — uruchom ją przed 053.';
  end if;
end $$;

-- -----------------------------------------------------------------------------
-- 1. Pliki .sql
-- -----------------------------------------------------------------------------

create or replace function public.practical_filename_valid(p_name text)
returns boolean
language sql
immutable
set search_path = public
as $$
  select p_name ~ '^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|sql|txt)$';
$$;

-- -----------------------------------------------------------------------------
-- 2. Tryb uruchamiania zadania: html | react | sql
-- -----------------------------------------------------------------------------

alter table practical_tasks drop constraint if exists practical_tasks_runtime_check;
alter table practical_tasks add constraint practical_tasks_runtime_check
  check (runtime in ('html', 'react', 'sql'));

comment on column practical_tasks.runtime is
  'html = strona statyczna, react = aplikacja JSX, sql = zapytania SQL w przeglądarce (WASM / przyszły adapter Docker).';

-- -----------------------------------------------------------------------------
-- 3. Walidacja testów: zachowuje wszystkie typy z 037 + dokłada sql_*
-- -----------------------------------------------------------------------------

create or replace function public.practical_tests_valid(p_tests jsonb)
returns boolean
language plpgsql
immutable
set search_path = public
as $$
declare
  item jsonb;
  n int;
  n_ids int;
  stmt_idx numeric;
begin
  if p_tests is null or jsonb_typeof(p_tests) <> 'array' then return false; end if;
  n := jsonb_array_length(p_tests);
  if n > 60 then return false; end if;

  for item in select * from jsonb_array_elements(p_tests) loop
    if jsonb_typeof(item) <> 'object' then return false; end if;
    if char_length(coalesce(item->>'id', '')) not between 1 and 40 then return false; end if;
    if char_length(coalesce(item->>'name', '')) not between 1 and 200 then return false; end if;
    if char_length(coalesce(item->>'description', '')) > 500 then return false; end if;

    if coalesce(item->>'type', '') not in (
      'file_not_empty','selector_count','selector_text','selector_attribute',
      'css_computed','html_lang_doctype','interaction',
      'images_alt','form_labels','heading_structure','css_media',
      'links_valid','no_js_errors','file_content','source_matches',
      'sql_query_result','sql_db_state'
    ) then return false; end if;

    if jsonb_typeof(item->'points') is distinct from 'number' then return false; end if;
    if (item->>'points')::numeric not between 0 and 100 then return false; end if;

    if item->>'type' = 'source_matches' then
      if not public.practical_filename_valid(coalesce(item->>'file', '')) then return false; end if;
      if coalesce(item->>'mode', '') not in ('contains','not_contains','regex') then return false; end if;
      if char_length(coalesce(item->>'value', '')) not between 1 and 500 then return false; end if;
    elsif item->>'type' = 'sql_query_result' then
      if not public.practical_filename_valid(coalesce(item->>'file', '')) then return false; end if;
      if not public.practical_filename_valid(coalesce(item->>'schemaFile', '')) then return false; end if;
      if char_length(btrim(coalesce(item->>'expectedSql', ''))) not between 1 and 4000 then return false; end if;
      if item ? 'statementIndex' and jsonb_typeof(item->'statementIndex') is not null and jsonb_typeof(item->'statementIndex') <> 'null' then
        if jsonb_typeof(item->'statementIndex') <> 'number' then return false; end if;
        stmt_idx := (item->>'statementIndex')::numeric;
        if stmt_idx <> trunc(stmt_idx) or stmt_idx not between 1 and 50 then return false; end if;
      end if;
    elsif item->>'type' = 'sql_db_state' then
      if not public.practical_filename_valid(coalesce(item->>'file', '')) then return false; end if;
      if not public.practical_filename_valid(coalesce(item->>'schemaFile', '')) then return false; end if;
      if char_length(btrim(coalesce(item->>'checkSql', ''))) not between 1 and 4000 then return false; end if;
      if char_length(btrim(coalesce(item->>'expected', ''))) not between 1 and 500 then return false; end if;
    end if;
  end loop;

  select count(distinct item2->>'id') into n_ids from jsonb_array_elements(p_tests) item2;
  return n_ids = n;
end;
$$;

-- Kontrola spójności istniejących zadań w bazie
do $$
declare
  v_zle int;
begin
  select count(*) into v_zle from practical_tasks
  where not public.practical_tests_valid(auto_tests)
     or not public.practical_files_valid(files)
     or not public.practical_files_valid(reference_files);
  if v_zle > 0 then
    raise exception 'Migracja 053: % zadan nie przechodzi nowej walidacji — sprawdz je przed dalszymi zmianami.', v_zle;
  end if;
end $$;
