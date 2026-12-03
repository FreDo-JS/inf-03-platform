-- =============================================================================
-- 047_praktyka_zero_jedynkowo.sql — ocena zero-jedynkowa w części praktycznej
--
-- Uruchom po 046_praktyka_ocena_kolezenska.sql.
--
-- Jak w arkuszach CKE: każdy test automatyczny i każde kryterium ręczne jest warte
-- dokładnie 1 pkt — spełnia albo nie spełnia, bez punktów cząstkowych.
--
-- Migracja:
--   1. przelicza zapisane oceny prac na 0/1 (zanim zmienią się punkty zadań):
--      * wynik automatu i korekta nauczyciela: zaliczony = 1, niezaliczony = 0,
--      * kryterium ręczne: spełnia, gdy nauczyciel dał co najmniej połowę punktów;
--   2. ustawia 1 pkt każdej pozycji we wszystkich zadaniach (także 007, 017, 027, 038),
--   3. liczy od nowa procent prac, które już go miały,
--   4. dokłada wyzwalacz, który przy każdym zapisie zadania ustawia 1 pkt każdej pozycji —
--      dzięki temu ponowne wgranie starych migracji (007, 017, 027, 038) i import zadania
--      z wagami nie wywracają się, tylko trafiają do bazy już zero-jedynkowo.
-- Procent wcześniej ocenionych prac może się zmienić (inne wagi pozycji) — to
-- świadoma decyzja użytkownika.
--
-- Pliki 007/017/027/038 zostają bez zmian (część z nich jest generowana, a wgrane
-- migracje się nie zmienia). Ponowne uruchomienie niczego nie psuje: dane 0/1
-- przeliczają się same na siebie.
-- =============================================================================

do $$
begin
  if to_regclass('public.practical_tasks') is null then
    raise exception 'Brakuje migracji 006_practical.sql — uruchom ją przed 047.';
  end if;
end $$;

-- -----------------------------------------------------------------------------
-- 1. Oceny prac na 0/1 (według punktów zadań sprzed zmiany)
-- -----------------------------------------------------------------------------

update practical_attempts a
set auto_results = coalesce((
      select jsonb_agg(r || jsonb_build_object('points', case when (r->>'passed')::boolean then 1 else 0 end))
      from jsonb_array_elements(a.auto_results) r), '[]'::jsonb),
    overrides = coalesce((
      select jsonb_agg(o || jsonb_build_object('points', case when (o->>'passed')::boolean then 1 else 0 end))
      from jsonb_array_elements(a.overrides) o), '[]'::jsonb)
where jsonb_array_length(a.auto_results) > 0 or jsonb_array_length(a.overrides) > 0;

update practical_attempts a
set manual_scores = coalesce((
      select jsonb_agg(m || jsonb_build_object('points',
        case
          when coalesce((c->>'points')::numeric, 0) > 0
               and coalesce((m->>'points')::numeric, 0) * 2 >= (c->>'points')::numeric then 1
          else 0
        end))
      from jsonb_array_elements(a.manual_scores) m
      left join practical_sessions s on s.id = a.session_id
      left join practical_tasks t on t.id = s.task_id
      left join lateral (
        select x from jsonb_array_elements(t.manual_criteria) x where x->>'id' = m->>'id' limit 1
      ) cc(c) on true
    ), '[]'::jsonb)
where jsonb_array_length(a.manual_scores) > 0;

-- -----------------------------------------------------------------------------
-- 2. Każda pozycja zadania za 1 pkt
-- -----------------------------------------------------------------------------

update practical_tasks t
set auto_tests = coalesce((
      select jsonb_agg(x || '{"points": 1}'::jsonb order by ord)
      from jsonb_array_elements(t.auto_tests) with ordinality as e(x, ord)), '[]'::jsonb),
    manual_criteria = coalesce((
      select jsonb_agg(x || '{"points": 1}'::jsonb order by ord)
      from jsonb_array_elements(t.manual_criteria) with ordinality as e(x, ord)), '[]'::jsonb)
where exists (select 1 from jsonb_array_elements(t.auto_tests) x where (x->>'points')::numeric is distinct from 1)
   or exists (select 1 from jsonb_array_elements(t.manual_criteria) x where (x->>'points')::numeric is distinct from 1);

-- -----------------------------------------------------------------------------
-- 3. Procent prac liczony od nowa tą samą funkcją co w panelu
-- -----------------------------------------------------------------------------

do $$
declare
  v_id uuid;
begin
  for v_id in select id from practical_attempts where final_percent is not null loop
    perform public.practical_recalc(v_id);
  end loop;
end $$;


-- -----------------------------------------------------------------------------
-- 4. Pilnowanie zasady w bazie: każda pozycja za 1 pkt przy każdym zapisie
-- -----------------------------------------------------------------------------
-- Wyzwalacz zamiast CHECK-a: CHECK odrzuciłby ponowne wgranie 007/017/027/038 (mają
-- jeszcze wagi) i import starszego pliku zadania. Wyzwalacz po prostu ustawia 1 pkt,
-- więc w bazie nigdy nie ma innych punktów, a nic się nie wywraca.

create or replace function public.practical_tasks_points_one()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.auto_tests := coalesce((
    select jsonb_agg(x || '{"points": 1}'::jsonb order by ord)
    from jsonb_array_elements(coalesce(new.auto_tests, '[]'::jsonb)) with ordinality as e(x, ord)
    where jsonb_typeof(x) = 'object'), '[]'::jsonb);
  new.manual_criteria := coalesce((
    select jsonb_agg(x || '{"points": 1}'::jsonb order by ord)
    from jsonb_array_elements(coalesce(new.manual_criteria, '[]'::jsonb)) with ordinality as e(x, ord)
    where jsonb_typeof(x) = 'object'), '[]'::jsonb);
  return new;
end;
$$;

-- wyzwalacz działa niezależnie od uprawnień do funkcji — nikt nie musi jej wywoływać
revoke all on function public.practical_tasks_points_one() from public, anon, authenticated;

drop trigger if exists practical_tasks_points_one on practical_tasks;
create trigger practical_tasks_points_one
  before insert or update of auto_tests, manual_criteria on practical_tasks
  for each row execute function public.practical_tasks_points_one();
