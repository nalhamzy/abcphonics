-- Row-level security assertions. Run by tests/run.sh after the stubs and the
-- migrations. Every check raises on failure, so psql ON_ERROR_STOP fails the run.
--
-- Callers are simulated the way PostgREST does it: SET ROLE to the API role
-- and put the user id in the request.jwt.claim.sub setting read by auth.uid().

\set QUIET on
\pset tuples_only on
set client_min_messages = notice;

-- ---------------------------------------------------------------------------
-- Helpers (schema t), callable by every role under test
-- ---------------------------------------------------------------------------
create schema t;
create sequence t.passed;

create function t.ok(p_cond boolean, p_name text) returns void
language plpgsql as $$
begin
  if p_cond is not true then
    raise exception 'FAILED: %', p_name;
  end if;
  perform nextval('t.passed');
  raise notice 'ok - %', p_name;
end $$;

-- Passes only if the statement is rejected for lack of privilege or by RLS.
create function t.denied(p_sql text, p_name text) returns void
language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when insufficient_privilege then
    perform t.ok(true, p_name);
    return;
  end;
  raise exception 'FAILED (statement was allowed): %', p_name;
end $$;

-- Row count of a query as seen by the current role.
create function t.n(p_sql text) returns bigint
language plpgsql as $$
declare v bigint;
begin
  execute format('select count(*) from (%s) q', p_sql) into v;
  return v;
end $$;

create function t.login(p_role text, p_uid text default '') returns void
language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', p_uid, false);
  execute format('set role %I', p_role);
end $$;

grant usage on schema t to anon, authenticated, service_role;
grant usage on sequence t.passed to anon, authenticated, service_role;
grant execute on all functions in schema t to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Fixtures (as superuser)
-- ---------------------------------------------------------------------------
\set a   '''00000000-0000-0000-0000-00000000000a'''
\set b   '''00000000-0000-0000-0000-00000000000b'''
\set boss '''00000000-0000-0000-0000-0000000000f1'''
\set rival '''00000000-0000-0000-0000-0000000000f2'''
\set org1 '''10000000-0000-0000-0000-000000000001'''
\set org2 '''10000000-0000-0000-0000-000000000002'''

insert into auth.users (id) values (:a), (:b), (:boss), (:rival);

insert into lessons (id, track_id, sort, is_free, status) values
  ('sv_01', 'survival', 1, true,  'published'),
  ('sv_02', 'survival', 2, true,  'published'),
  ('sv_99', 'survival', 99, false, 'draft'),
  ('dr_01', 'driver',   1, true,  'published');
insert into lesson_i18n (lesson_id, lang, title) values
  ('sv_01', 'bn', 'published lesson'), ('sv_99', 'bn', 'draft lesson');
insert into phrases (id, arabic, latin, status) values
  ('ph_pub',   'شلونك',     'shlonak',   'published'),
  ('ph_draft', 'وين الدوام', 'wen id-dawam', 'draft');
insert into phrase_i18n (phrase_id, lang, translation, pronunciation) values
  ('ph_pub', 'bn', 'কেমন আছেন', 'শ্লোনাক'), ('ph_draft', 'bn', 'draft', 'draft');
insert into audio (phrase_id, voice, speed, source, url) values
  ('ph_pub', 'male', 'normal', 'studio', 'a.opus'), ('ph_draft', 'male', 'normal', 'studio', 'b.opus');
insert into steps (id, lesson_id, sort, type, payload) values
  ('st_pub', 'sv_01', 1, 'speak', '{"phrase_id":"ph_pub"}'),
  ('st_draft', 'sv_99', 1, 'speak', '{"phrase_id":"ph_draft"}');
insert into phrase_variants (phrase_id, arabic) values ('ph_pub', 'اشلونك');
insert into packs (id, track_id, lang, version, url, size_bytes, sha256, published_at) values
  ('survival_bn_1', 'survival', 'bn', 1, 'p1.zip', 100, 'x', now() - interval '1 day'),
  ('survival_bn_2', 'survival', 'bn', 2, 'p2.zip', 100, 'x', null);

insert into profiles (user_id, display_name, lang, job, country) values
  (:a, 'Rafiq', 'bn', 'construction', 'OM'), (:b, 'Imran', 'ur', 'driver', 'SA');
insert into lesson_progress (user_id, lesson_id, completed_at, best_score, attempts) values
  (:a, 'sv_01', now(), 80, 1), (:a, 'dr_01', now(), 90, 1),
  (:b, 'sv_01', now(), 60, 2), (:b, 'sv_02', now(), 70, 1);
insert into saved_phrases (user_id, source_text, arabic) values
  (:a, 'a private text', 'نص'), (:b, 'b private text', 'نص');
insert into speech_attempts (user_id, phrase_id, score, band) values
  (:a, 'ph_pub', 80, 'green'), (:a, 'ph_pub', 60, 'amber'), (:b, 'ph_pub', 40, 'red');
insert into streaks (user_id, current, longest, freezes, last_active) values
  (:a, 3, 5, 1, current_date), (:b, 0, 2, 0, current_date - 30);
insert into certificates (user_id, track_id, name_on_cert, avg_score) values
  (:a, 'survival', 'Rafiq', 82);
insert into entitlements (user_id, kind, source_ref, ends_at) values
  (:a, 'week_pass', 'tok_a', now() + interval '7 days');
insert into usage_counters (user_id, day, speech_checks) values (:a, current_date, 3);
insert into translation_cache (hash, lang, source_text, arabic, pronunciation) values
  ('h1', 'bn', 'something another user typed', 'نص', 'x');

insert into organizations (id, name) values (:org1, 'Org One'), (:org2, 'Org Two');
insert into org_members (org_id, user_id, role) values
  (:org1, :boss, 'viewer'), (:org2, :rival, 'owner');
insert into seat_batches (id, org_id, seats, track_ids, starts_at, ends_at) values
  ('20000000-0000-0000-0000-000000000001', :org1, 3, '{survival}', current_date - 10, current_date + 80),
  ('20000000-0000-0000-0000-000000000002', :org2, 1, '{}',         current_date - 10, current_date + 80);
insert into seats (id, batch_id, code, worker_user_id, worker_label, claimed_at) values
  ('30000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', 'AAAA2222', :a,   'Mason - Rafiq', now()),
  ('30000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', 'BBBB3333', null, 'Driver - spare', null),
  ('30000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000002', 'CCCC4444', :b,   'Driver - Imran', now());

-- ---------------------------------------------------------------------------
-- 1. Users see and change only their own rows
-- ---------------------------------------------------------------------------
select t.login('authenticated', :a);
do $$
begin
  perform t.ok(t.n('select * from lesson_progress') = 2, 'A sees exactly own lesson_progress');
  perform t.ok(t.n($q$select * from lesson_progress where user_id <> '00000000-0000-0000-0000-00000000000a'$q$) = 0,
               'A cannot read B lesson_progress');
  perform t.ok(t.n('select * from saved_phrases') = 1, 'A sees exactly own saved_phrases');
  perform t.ok(t.n($q$select * from saved_phrases where source_text like 'b private%'$q$) = 0,
               'A cannot read B saved_phrases');
  perform t.ok(t.n('select * from profiles') = 1, 'A sees only own profile');
  perform t.ok(t.n('select * from speech_attempts') = 2, 'A sees only own speech_attempts');
  perform t.ok(t.n('select * from streaks') = 1, 'A sees only own streak');

  perform t.denied($q$insert into lesson_progress (user_id, lesson_id) values ('00000000-0000-0000-0000-00000000000b', 'dr_01')$q$,
                   'A cannot insert lesson_progress for B');
  perform t.denied($q$insert into saved_phrases (user_id, arabic) values ('00000000-0000-0000-0000-00000000000b', 'x')$q$,
                   'A cannot insert saved_phrases for B');

  update lesson_progress set best_score = 0 where user_id = '00000000-0000-0000-0000-00000000000b';
  delete from saved_phrases where user_id = '00000000-0000-0000-0000-00000000000b';
  update lesson_progress set best_score = 85 where lesson_id = 'sv_01';
  insert into saved_phrases (user_id, arabic) values ('00000000-0000-0000-0000-00000000000a', 'جديد');
  perform t.ok(t.n('select * from saved_phrases') = 2, 'A can insert own saved_phrases');

  update profiles set display_name = 'Rafiq H.';
  perform t.ok((select display_name from profiles) = 'Rafiq H.', 'A can update own display_name');
  perform t.denied($q$update profiles set org_seat_id = '30000000-0000-0000-0000-000000000003'$q$,
                   'A cannot set own org_seat_id');
end $$;

reset role;
do $$
begin
  perform t.ok((select best_score from lesson_progress
                 where user_id = '00000000-0000-0000-0000-00000000000b' and lesson_id = 'sv_01') = 60,
               'A update of B lesson_progress changed nothing');
  perform t.ok((select count(*) from saved_phrases
                 where user_id = '00000000-0000-0000-0000-00000000000b') = 1,
               'A delete of B saved_phrases removed nothing');
  perform t.ok((select best_score from lesson_progress
                 where user_id = '00000000-0000-0000-0000-00000000000a' and lesson_id = 'sv_01') = 85,
               'A update of own lesson_progress applied');
end $$;

-- ---------------------------------------------------------------------------
-- 2. Content: published only, read only
-- ---------------------------------------------------------------------------
select t.login('anon');
do $$
begin
  perform t.ok(t.n($q$select * from phrases where id = 'ph_pub'$q$) = 1, 'anon reads a published phrase');
  perform t.ok(t.n($q$select * from phrases where id = 'ph_draft'$q$) = 0, 'anon cannot read a draft phrase');
  perform t.ok(t.n('select * from phrase_i18n') = 1, 'anon reads phrase_i18n of published phrases only');
  perform t.ok(t.n('select * from audio') = 1, 'anon reads audio of published phrases only');
  perform t.ok(t.n('select * from lessons') = 3, 'anon reads published lessons only');
  perform t.ok(t.n('select * from lesson_i18n') = 1, 'anon reads lesson_i18n of published lessons only');
  perform t.ok(t.n('select * from steps') = 1, 'anon reads steps of published lessons only');
  perform t.ok(t.n('select * from packs') = 1, 'anon reads published packs only');
  perform t.ok(t.n('select * from languages') = 4, 'languages seeded and public');
  perform t.ok(t.n('select * from tracks') = 5, 'tracks seeded and public');
  perform t.ok(t.n('select * from tracks where is_free') = 1, 'only survival is a free track');

  perform t.denied('select * from phrase_variants', 'anon cannot read phrase_variants');
  perform t.denied($q$insert into phrases (id, arabic, latin) values ('x', 'x', 'x')$q$, 'anon cannot insert phrases');
  perform t.denied($q$update phrases set status = 'published'$q$, 'anon cannot publish phrases');
  perform t.denied('select * from profiles', 'anon cannot read profiles');
  perform t.denied('select * from lesson_progress', 'anon cannot read lesson_progress');
  perform t.denied('select * from translation_cache', 'anon cannot read translation_cache');
  perform t.denied('select * from seats', 'anon cannot read seats');
end $$;

select t.login('authenticated', :a);
do $$
begin
  perform t.ok(t.n($q$select * from phrases where id = 'ph_draft'$q$) = 0, 'authenticated cannot read a draft phrase');
  perform t.denied($q$update lessons set status = 'published' where id = 'sv_99'$q$, 'authenticated cannot publish lessons');
end $$;

-- ---------------------------------------------------------------------------
-- 3. Money, usage, scores, cache: no client writes
-- ---------------------------------------------------------------------------
do $$
begin
  perform t.ok(t.n('select * from entitlements') = 1, 'A reads own entitlements');
  perform t.ok(t.n('select * from usage_counters') = 1, 'A reads own usage_counters');
  perform t.ok(t.n('select * from certificates') = 1, 'A reads own certificate');

  perform t.denied($q$insert into entitlements (user_id, kind, source_ref)
                      values ('00000000-0000-0000-0000-00000000000a', 'lifetime', 'forged')$q$,
                   'authenticated cannot insert entitlements');
  perform t.denied($q$update entitlements set ends_at = null$q$, 'authenticated cannot extend entitlements');
  perform t.denied($q$insert into usage_counters (user_id, day)
                      values ('00000000-0000-0000-0000-00000000000a', current_date + 1)$q$,
                   'authenticated cannot insert usage_counters');
  perform t.denied($q$update usage_counters set speech_checks = 0$q$, 'authenticated cannot reset usage_counters');
  perform t.denied($q$insert into purchases (user_id, product_id, purchase_token, state)
                      values ('00000000-0000-0000-0000-00000000000a', 'lifetime_unlock', 't', 'purchased')$q$,
                   'authenticated cannot insert purchases');
  perform t.denied($q$insert into speech_attempts (user_id, phrase_id, score, band)
                      values ('00000000-0000-0000-0000-00000000000a', 'ph_pub', 100, 'green')$q$,
                   'authenticated cannot forge speech_attempts');
  perform t.denied($q$insert into certificates (user_id, track_id, name_on_cert, avg_score)
                      values ('00000000-0000-0000-0000-00000000000a', 'driver', 'x', 100)$q$,
                   'authenticated cannot issue certificates');
  perform t.denied('select * from translation_cache', 'authenticated cannot read translation_cache');
  perform t.denied('select * from audit_log', 'authenticated cannot read audit_log');
  perform t.denied('select * from seat_claim_attempts', 'authenticated cannot read seat_claim_attempts');
  perform t.denied($q$select consume_usage('00000000-0000-0000-0000-00000000000a', current_date, 'speech_checks', 999)$q$,
                   'authenticated cannot call consume_usage');
end $$;

-- ---------------------------------------------------------------------------
-- 4. Append-only tables
-- ---------------------------------------------------------------------------
do $$
begin
  insert into progress_events (id, user_id, type, item_id, client_ts)
  values ('40000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-00000000000a',
          'lesson_completed', 'sv_01', now());
  perform t.ok(t.n('select * from progress_events') = 1, 'A can append own progress event');
  perform t.denied($q$insert into progress_events (id, user_id, type, item_id, client_ts)
                      values ('40000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-00000000000b',
                              'lesson_completed', 'sv_01', now())$q$,
                   'A cannot append a progress event for B');
  perform t.denied('update progress_events set item_id = ''sv_02''', 'progress events cannot be updated');
  perform t.denied('delete from progress_events', 'progress events cannot be deleted');

  insert into consents (user_id, kind, granted, policy_version)
  values ('00000000-0000-0000-0000-00000000000a', 'help_improve', true, '2026-12');
  perform t.ok(t.n('select * from consents') = 1, 'A can record own consent');
  perform t.denied('update consents set granted = false', 'consents cannot be rewritten');
end $$;

-- ---------------------------------------------------------------------------
-- 5. Organisations: own org only, aggregates only
-- ---------------------------------------------------------------------------
select t.login('authenticated', :boss);
do $$
declare
  r record;
begin
  perform t.ok(t.n('select * from organizations') = 1, 'viewer sees only own organisation');
  perform t.ok(t.n('select * from seat_batches') = 1, 'viewer sees only own seat batches');
  perform t.ok(t.n('select id, code, worker_label from seats') = 2, 'viewer sees only own org seats');
  perform t.denied('select worker_user_id from seats', 'viewer cannot read seats.worker_user_id');
  perform t.denied($q$update seats set worker_label = 'x'$q$, 'viewer cannot write seats directly');
  perform t.ok(t.n('select * from lesson_progress') = 0, 'viewer has no direct access to worker lesson_progress');
  perform t.ok(t.n('select * from speech_attempts') = 0, 'viewer has no direct access to worker speech_attempts');
  perform t.ok(t.n('select * from saved_phrases') = 0, 'viewer has no access to worker saved_phrases');
  perform t.ok(t.n('select * from certificates') = 0, 'viewer has no direct access to worker certificates');

  perform t.ok(t.n($q$select * from org_seat_progress('10000000-0000-0000-0000-000000000001')$q$) = 2,
               'org_seat_progress returns one row per seat of the org');

  select * into r from org_seat_progress('10000000-0000-0000-0000-000000000001')
   where seat_id = '30000000-0000-0000-0000-000000000001';
  perform t.ok(r.worker_label = 'Mason - Rafiq' and r.status = 'active', 'claimed seat: label and active status');
  perform t.ok(r.lessons_completed = 1, 'lessons counted only in the batch tracks (survival, not driver)');
  perform t.ok(r.avg_score = 70, 'average speech score aggregated');
  perform t.ok(r.last_active = current_date, 'last active date exposed');
  perform t.ok(r.certificates = 1, 'certificates counted');

  select * into r from org_seat_progress('10000000-0000-0000-0000-000000000001')
   where seat_id = '30000000-0000-0000-0000-000000000002';
  perform t.ok(r.status = 'unclaimed' and r.lessons_completed = 0 and r.avg_score is null,
               'unclaimed seat has no progress');

  perform t.denied($q$select * from org_seat_progress('10000000-0000-0000-0000-000000000002')$q$,
                   'viewer cannot read another organisation''s progress');
end $$;

select t.login('authenticated', :b);
do $$
begin
  perform t.denied($q$select * from org_seat_progress('10000000-0000-0000-0000-000000000001')$q$,
                   'non-member cannot call org_seat_progress');
  perform t.ok(t.n('select * from organizations') = 0, 'non-member sees no organisations');
  perform t.ok(t.n('select id, code from seats') = 1, 'worker sees only the seat they hold');
end $$;

select t.login('anon');
do $$
begin
  perform t.denied($q$select * from org_seat_progress('10000000-0000-0000-0000-000000000001')$q$,
                   'anon cannot call org_seat_progress');
end $$;

-- ---------------------------------------------------------------------------
-- 6. consume_usage (service role): atomic daily limit
-- ---------------------------------------------------------------------------
select t.login('service_role');
do $$
declare
  u uuid := '00000000-0000-0000-0000-00000000000b';
begin
  perform t.ok(consume_usage(u, current_date, 'speech_checks', 2) = 1, 'first unit creates the counter row');
  perform t.ok(consume_usage(u, current_date, 'speech_checks', 2) = 2, 'second unit reaches the limit');
  perform t.ok(consume_usage(u, current_date, 'speech_checks', 2) is null, 'third unit is refused');
  perform t.ok(consume_usage(u, current_date, 'translations', 1) = 1, 'translations counted separately');
  perform t.ok(consume_usage(u, current_date, 'speech_checks', 0) is null, 'zero limit is refused');
  perform t.ok((select speech_checks from usage_counters where user_id = u and day = current_date) = 2,
               'counter never exceeds the limit');
end $$;

reset role;
do $$
begin
  raise notice 'ALL RLS TESTS PASSED (% assertions)', currval('t.passed');
end $$;
