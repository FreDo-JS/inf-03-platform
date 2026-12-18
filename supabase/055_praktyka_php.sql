-- =============================================================================
-- 055_praktyka_php.sql — moduł Praktyka w trybie PHP + mysqli (INF.03)
--
-- Uruchom po 053_praktyka_sql.sql.
--
-- Trzy zmiany w warstwie zadania:
--   1. pliki `.php` — skrypty serwera pisane przez ucznia (np. index.php)
--   2. `practical_tasks.runtime` — dopuszcza czwarty tryb: 'php'
--   3. nowy typ testu automatycznego `php_request` — symuluje żądanie GET/POST
--      do pliku PHP na świeżej kopii bazy startowej i weryfikuje wyrenderowaną
--      treść HTML oraz opcjonalnie stan bazy po wykonaniu skryptu (checkSql).
--
-- Bezpieczeństwo:
--   - `postData`, `bodyValue`, `checkSql` i `expectedSqlValue` leżą w `auto_tests`,
--     więc `practical_task_public` w trybie egzaminacyjnym nie zdradza ich uczniowi.
--   - Silnik wykonania działa w przeglądarce (Web Worker + PHP 8.3 WASM + mysqli),
--     a warstwa kontraktu `PhpExecutor` pozwala w przyszłości podpiąć kontener
--     Docker PHP/MariaDB na VPS bez żadnych zmian w bazie zadań.
-- =============================================================================

do $$
begin
  if not public.practical_filename_valid('baza.sql') then
    raise exception 'Brakuje migracji 053_praktyka_sql.sql — uruchom ją przed 055.';
  end if;
end $$;

-- -----------------------------------------------------------------------------
-- 1. Pliki .php
-- -----------------------------------------------------------------------------

create or replace function public.practical_filename_valid(p_name text)
returns boolean
language sql
immutable
set search_path = public
as $$
  select p_name ~ '^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|php|sql|txt)$';
$$;

-- -----------------------------------------------------------------------------
-- 2. Tryb uruchamiania zadania: html | react | sql | php
-- -----------------------------------------------------------------------------

alter table practical_tasks drop constraint if exists practical_tasks_runtime_check;
alter table practical_tasks add constraint practical_tasks_runtime_check
  check (runtime in ('html', 'react', 'sql', 'php'));

comment on column practical_tasks.runtime is
  'html = strona statyczna, react = aplikacja JSX, sql = zapytania SQL (WASM), php = PHP 8.3 + mysqli w przeglądarce (WASM / przyszły adapter Docker).';

-- -----------------------------------------------------------------------------
-- 3. Walidacja testów: zachowuje wszystkie typy z 053 + dokłada php_request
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
  v_page text;
  v_method text;
  v_body_mode text;
  v_check_sql text;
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
      'sql_query_result','sql_db_state','php_request'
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
    elsif item->>'type' = 'php_request' then
      v_page := coalesce(item->>'page', '');
      if not public.practical_filename_valid(v_page) or right(v_page, 4) <> '.php' then return false; end if;

      v_method := coalesce(nullif(item->>'method', ''), 'GET');
      if v_method not in ('GET', 'POST') then return false; end if;

      if char_length(coalesce(item->>'query', '')) > 1000 then return false; end if;

      if item ? 'postData' and jsonb_typeof(item->'postData') is not null and jsonb_typeof(item->'postData') <> 'null' then
        if jsonb_typeof(item->'postData') <> 'object' then return false; end if;
      end if;

      if coalesce(item->>'schemaFile', '') <> '' then
        if not public.practical_filename_valid(item->>'schemaFile') then return false; end if;
      end if;

      v_body_mode := coalesce(item->>'bodyMode', '');
      if v_body_mode <> '' then
        if v_body_mode not in ('contains', 'not_contains', 'regex') then return false; end if;
        if char_length(coalesce(item->>'bodyValue', '')) not between 1 and 500 then return false; end if;
      end if;

      v_check_sql := btrim(coalesce(item->>'checkSql', ''));
      if v_check_sql <> '' then
        if char_length(v_check_sql) > 4000 then return false; end if;
        if char_length(btrim(coalesce(item->>'expectedSqlValue', ''))) not between 1 and 500 then return false; end if;
      end if;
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
    raise exception 'Migracja 055: % zadan nie przechodzi nowej walidacji — sprawdz je przed dalszymi zmianami.', v_zle;
  end if;
end $$;
