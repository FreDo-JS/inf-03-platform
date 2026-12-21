-- =============================================================================
-- 058_praktyka_obrazy.sql — obrazy w zadaniach praktycznych (idempotentne)
-- =============================================================================
-- Arkusz z obrazami (np. zdjęcia produktu) potrzebuje plików graficznych. Pliki
-- projektu są tekstowe, więc obraz jest zapisany jako adres data URI
-- (data:image/webp;base64,…). Uczeń używa w kodzie zwykłej nazwy pliku.
--   1. Nazwy plików: dochodzą png, jpg, jpeg, gif, webp (bez SVG — może mieć skrypt).
--   2. Treść pliku graficznego musi być poprawnym obrazem data URI.
--   3. Limit testów w zadaniu: 60 → 80 (jeden myślnik z arkusza = jeden test = 1 pkt).
--   4. Obrazy z zadania są zablokowane jak baza.sql, w każdym trybie uruchamiania.
--      Uczeń nie musi ich odsyłać przy zapisie (aplikacja ich nie wysyła), ale jeśli
--      przyśle, muszą być identyczne z wzorcem.
--   5. Stan podejścia nie powtarza obrazów w plikach ucznia, a w poczekalni (odpytywanej
--      co 5 s przez całą klasę) nie wysyła ich wcale — przyjdą z chwilą startu sesji.
-- Wymaga 057.
-- =============================================================================

create or replace function public.practical_filename_valid(p_name text)
returns boolean
language sql
immutable
set search_path = public
as $$
  select p_name ~ '^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|php|sql|txt|png|jpg|jpeg|gif|webp)$';
$$;

-- files: [{"name":"index.html","content":"..."}] — max 15 plików, 200 KB na plik, 1 MB łącznie
create or replace function public.practical_files_valid(p_files jsonb)
returns boolean
language plpgsql
immutable
set search_path = public
as $$
declare
  item jsonb;
  total int := 0;
  n_names int;
  n_items int;
begin
  if p_files is null or jsonb_typeof(p_files) <> 'array' then return false; end if;
  n_items := jsonb_array_length(p_files);
  if n_items > 15 then return false; end if;

  for item in select * from jsonb_array_elements(p_files) loop
    if jsonb_typeof(item) <> 'object' then return false; end if;
    if jsonb_typeof(item->'name') is distinct from 'string' then return false; end if;
    if jsonb_typeof(item->'content') is distinct from 'string' then return false; end if;
    if not public.practical_filename_valid(item->>'name') then return false; end if;
    if octet_length(item->>'content') > 200000 then return false; end if;
    -- plik graficzny to wyłącznie obraz rastrowy w data URI — nic innego tu nie przejdzie
    if item->>'name' ~ '\.(png|jpg|jpeg|gif|webp)$'
       and item->>'content' !~ '^data:image/(png|jpeg|gif|webp);base64,[A-Za-z0-9+/]+={0,2}$' then
      return false;
    end if;
    total := total + octet_length(item->>'content');
  end loop;

  if total > 1000000 then return false; end if;

  select count(distinct item2->>'name') into n_names from jsonb_array_elements(p_files) item2;
  return n_names = n_items;  -- bez duplikatów nazw
end;
$$;

-- Walidacja testów: treść z 055, zmienia się tylko limit (60 → 80)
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
  if n > 80 then return false; end if;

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

-- -----------------------------------------------------------------------------
-- Zablokowane pliki: baza.sql (sql/php, jak w 057) oraz obrazy z zadania (każdy tryb)
-- -----------------------------------------------------------------------------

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
  -- obraz z zadania: brak jest dozwolony (serwer ma wzorzec), podmiana nie
  if exists (
    select 1
    from jsonb_array_elements(p_task.files) t
    join jsonb_array_elements(p_files) f on f->>'name' = t->>'name'
    where t->>'name' ~ '\.(png|jpg|jpeg|gif|webp)$'
      and (f->>'content') is distinct from (t->>'content')
  ) then
    raise exception 'locked_file_modified' using errcode = '22023';
  end if;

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
  if p_files is null or jsonb_typeof(p_files) <> 'array' then
    return p_files;
  end if;

  -- wzorce zablokowanych plików według nazwy (baza.sql bez względu na wielkość liter, jak w 057)
  select coalesce(jsonb_object_agg(case when lower(f->>'name') = 'baza.sql' then 'baza.sql' else f->>'name' end, f), '{}'::jsonb)
  into v_locked
  from jsonb_array_elements(p_task.files) f
  where f->>'name' ~ '\.(png|jpg|jpeg|gif|webp)$'
     or (p_task.runtime in ('sql', 'php') and lower(f->>'name') = 'baza.sql');

  if v_locked = '{}'::jsonb then
    return p_files;
  end if;

  select coalesce(jsonb_agg(coalesce(v_locked->(case when lower(f->>'name') = 'baza.sql' then 'baza.sql' else f->>'name' end), f) order by ord), '[]'::jsonb)
  into v_out
  from jsonb_array_elements(p_files) with ordinality as t(f, ord);

  -- brakujące dokładamy na końcu, w kolejności z zadania
  select v_out || coalesce(jsonb_agg(f order by ord), '[]'::jsonb)
  into v_out
  from jsonb_array_elements(p_task.files) with ordinality as t(f, ord)
  where v_locked ? (case when lower(f->>'name') = 'baza.sql' then 'baza.sql' else f->>'name' end)
    and not exists (
      select 1 from jsonb_array_elements(p_files) s
      where s->>'name' = f->>'name' or (lower(f->>'name') = 'baza.sql' and lower(s->>'name') = 'baza.sql')
    );

  return v_out;
end;
$$;
revoke all on function public.practical_restore_locked_files(practical_tasks, jsonb) from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- Stan podejścia: obrazy tylko raz i tylko wtedy, gdy są potrzebne
-- -----------------------------------------------------------------------------

create or replace function public.practical_without_images(p_files jsonb)
returns jsonb
language sql
immutable
set search_path = public
as $$
  select coalesce(jsonb_agg(f order by ord), '[]'::jsonb)
  from jsonb_array_elements(p_files) with ordinality as t(f, ord)
  where f->>'name' !~ '\.(png|jpg|jpeg|gif|webp)$';
$$;
revoke all on function public.practical_without_images(jsonb) from public, anon, authenticated;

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
    'last_saved_at', p_attempt.last_saved_at,
    'ended_reason', p_attempt.ended_reason,
    'session', jsonb_build_object(
      'id', s.id,
      'status', s.status,
      'allow_paste', s.allow_paste,
      'minutes', s.minutes,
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

-- Kontrola: istniejące zadania muszą spełniać nowe reguły
do $$
declare
  v_bad text;
begin
  select string_agg(title, ', ') into v_bad
  from practical_tasks
  where not public.practical_files_valid(files)
     or not public.practical_files_valid(reference_files)
     or not public.practical_tests_valid(auto_tests);
  if v_bad is not null then
    raise exception '058: zadania niezgodne z walidacją: %', v_bad;
  end if;
end;
$$;
