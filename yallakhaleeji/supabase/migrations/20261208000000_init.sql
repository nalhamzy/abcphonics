-- Yalla Khaleeji — initial schema (SPEC §6) with row-level security (SPEC §13).
--
-- Table and column names follow SPEC §6 exactly. Anything the spec does not
-- list is marked "beyond spec §6" with the spec behaviour that requires it.
--
-- Access model:
--   * anon / authenticated (the app, incl. anonymous sign-ins) get only the
--     grants and policies written here. Nothing relies on Supabase's default
--     "grant all" on public tables: those grants are revoked at the bottom.
--   * service_role (Edge Functions) bypasses RLS and is the only writer of
--     money, seat, usage, cache and audit tables.

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

-- ===========================================================================
-- CONTENT (authored in the admin CMS, published to packs)
-- ===========================================================================

create table languages (
  code        text primary key,           -- ur, hi, bn, en
  name_native text not null,
  script      text not null,              -- ISO 15924: Arab, Deva, Beng, Latn
  rtl         boolean not null default false
);

create table tracks (
  id      text primary key,
  slug    text not null unique,
  icon    text,
  sort    int not null default 0,
  is_free boolean not null default false
);

create table track_i18n (
  track_id    text not null references tracks on delete cascade,
  lang        text not null references languages,
  title       text not null,
  description text,
  primary key (track_id, lang)
);

create table lessons (
  id          text primary key,
  track_id    text not null references tracks on delete restrict,
  sort        int not null,
  scene_image text,
  is_free     boolean not null default false,
  status      text not null default 'draft'
              check (status in ('draft', 'review', 'published')),
  unique (track_id, sort)
);

create table lesson_i18n (
  lesson_id text not null references lessons on delete cascade,
  lang      text not null references languages,
  title     text not null,
  situation text,
  primary key (lesson_id, lang)
);

create table phrases (
  id          text primary key,
  arabic      text not null,   -- Gulf Arabic, Arabic script, diacritics where needed
  latin       text not null,   -- Latin-letter pronunciation, used for search and English UI
  gender_form text check (gender_form in ('m', 'f', 'neutral')),  -- addressee
  category    text,            -- phrasebook category or null
  tags        text[] not null default '{}',
  status      text not null default 'draft'
              check (status in ('draft', 'review', 'published'))
);
create index phrases_category_idx on phrases (category) where category is not null;

create table phrase_i18n (
  phrase_id     text not null references phrases on delete cascade,
  lang          text not null references languages,
  translation   text not null,   -- meaning in the learner's language
  pronunciation text not null,   -- Arabic sounds in the learner's script
  note          text,            -- usage or culture tip
  reviewed_by   uuid,
  reviewed_at   timestamptz,
  primary key (phrase_id, lang)
);
-- SPEC §9 step 2: fuzzy match of "Say it for me" input against reviewed phrases.
create index phrase_i18n_translation_trgm_idx
  on phrase_i18n using gin (translation extensions.gin_trgm_ops);

create table audio (
  id          uuid primary key default gen_random_uuid(),
  phrase_id   text not null references phrases on delete cascade,
  voice       text not null check (voice in ('male', 'female')),
  speed       text not null check (speed in ('normal', 'slow')),
  source      text not null check (source in ('studio', 'tts')),
  url         text not null,
  duration_ms int check (duration_ms > 0),
  sha256      text,
  unique (phrase_id, voice, speed)
);

create table steps (
  id        text primary key,
  lesson_id text not null references lessons on delete cascade,
  sort      int not null,
  type      text not null check (type in (
              'listen_intro', 'listen_choose_meaning', 'listen_choose_reply',
              'speak', 'build_phrase', 'roleplay', 'culture_tip')),
  payload   jsonb not null,    -- phrase ids, distractor ids, dialogue lines, speaker roles
  unique (lesson_id, sort)
);

create table packs (
  id           text primary key,
  track_id     text not null references tracks on delete cascade,
  lang         text not null references languages,
  version      int not null check (version > 0),
  url          text not null,
  size_bytes   int not null check (size_bytes > 0),
  sha256       text not null,
  published_at timestamptz,
  unique (track_id, lang, version)
);

-- ACCEPTED VARIANTS for speech scoring (server-side only)
create table phrase_variants (
  phrase_id text not null references phrases on delete cascade,
  arabic    text not null,
  primary key (phrase_id, arabic)
);

-- ===========================================================================
-- MONEY AND BUSINESS (declared before profiles so profiles can reference seats)
-- ===========================================================================

create table organizations (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  country       text,
  billing_email text,
  created_at    timestamptz not null default now()
);

create table org_members (
  org_id  uuid not null references organizations on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  role    text not null check (role in ('owner', 'admin', 'viewer')),
  primary key (org_id, user_id)
);
create index org_members_user_idx on org_members (user_id);

create table seat_batches (
  id          uuid primary key default gen_random_uuid(),
  org_id      uuid not null references organizations on delete cascade,
  seats       int not null check (seats > 0),
  track_ids   text[] not null default '{}',   -- empty = all tracks
  starts_at   date not null,
  ends_at     date not null,
  invoice_ref text,
  check (ends_at >= starts_at)
);
create index seat_batches_org_idx on seat_batches (org_id);

create table seats (
  id             uuid primary key default gen_random_uuid(),
  batch_id       uuid not null references seat_batches on delete cascade,
  code           text not null unique
                 check (code ~ '^[0-9A-HJKMNP-TV-Z]{8}$'),  -- Crockford base32, SPEC §13
  worker_user_id uuid references auth.users on delete set null,
  worker_label   text,
  claimed_at     timestamptz
);
create index seats_batch_idx on seats (batch_id);
-- A worker holds at most one seat at a time (profiles.org_seat_id is single-valued).
create unique index seats_worker_uidx on seats (worker_user_id)
  where worker_user_id is not null;

-- ===========================================================================
-- USERS AND PROGRESS
-- ===========================================================================

create table profiles (
  user_id       uuid primary key references auth.users on delete cascade,
  display_name  text,
  lang          text references languages,
  job           text check (job in ('driver', 'construction', 'domestic', 'shop', 'other')),
  country       text check (country ~ '^[A-Z]{2}$'),   -- ISO 3166-1; null = "not yet, going soon"
  reminder_time time,
  created_at    timestamptz not null default now(),
  org_seat_id   uuid references seats on delete set null   -- written by /org/claim only
);

create table lesson_progress (
  user_id      uuid not null references auth.users on delete cascade,
  lesson_id    text not null references lessons on delete cascade,
  completed_at timestamptz,
  best_score   int check (best_score between 0 and 100),
  attempts     int not null default 0 check (attempts >= 0),
  primary key (user_id, lesson_id)
);

create table review_items (
  user_id       uuid not null references auth.users on delete cascade,
  phrase_id     text not null references phrases on delete cascade,
  due_at        date not null,
  interval_days int not null default 1 check (interval_days > 0),
  ease          real not null default 2.5,
  lapses        int not null default 0 check (lapses >= 0),
  primary key (user_id, phrase_id)
);
create index review_items_due_idx on review_items (user_id, due_at);

create table speech_attempts (   -- no audio stored
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users on delete cascade,
  phrase_id  text not null references phrases on delete cascade,
  score      int not null check (score between 0 and 100),
  band       text not null check (band in ('green', 'amber', 'red')),
  created_at timestamptz not null default now()
);
create index speech_attempts_user_idx on speech_attempts (user_id, created_at desc);

create table saved_phrases (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references auth.users on delete cascade,
  source_text      text,
  arabic           text not null,
  pronunciation    text,
  translation_back text,
  audio_url        text,
  created_at       timestamptz not null default now()
);
create index saved_phrases_user_idx on saved_phrases (user_id, created_at desc);

create table streaks (
  user_id     uuid primary key references auth.users on delete cascade,
  current     int not null default 0 check (current >= 0),
  longest     int not null default 0 check (longest >= 0),
  freezes     int not null default 0 check (freezes between 0 and 2),   -- SPEC F9: holds up to 2
  last_active date
);

create table certificates (
  -- Unguessable public id: it is the path of verify.yallakhaleeji.app/c/{id}.
  id           text primary key default replace(gen_random_uuid()::text, '-', ''),
  user_id      uuid not null references auth.users on delete cascade,
  track_id     text not null references tracks on delete restrict,
  name_on_cert text not null,
  avg_score    int not null check (avg_score between 0 and 100),
  issued_at    timestamptz not null default now(),
  revoked      boolean not null default false,
  unique (user_id, track_id)
);

create table entitlements (
  user_id    uuid not null references auth.users on delete cascade,
  kind       text not null check (kind in ('lifetime', 'week_pass', 'org_seat')),
  source_ref text not null,     -- purchase token, or seat id for org_seat
  starts_at  timestamptz not null default now(),
  ends_at    timestamptz,       -- null = never expires (lifetime)
  primary key (user_id, kind, source_ref)
);

create table purchases (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references auth.users on delete cascade,
  product_id     text not null,
  purchase_token text not null unique,
  state          text not null,
  raw            jsonb,
  created_at     timestamptz not null default now()
);
create index purchases_user_idx on purchases (user_id);

create table usage_counters (
  user_id       uuid not null references auth.users on delete cascade,
  day           date not null,
  speech_checks int not null default 0 check (speech_checks >= 0),
  translations  int not null default 0 check (translations >= 0),
  ad_rewards    int not null default 0 check (ad_rewards >= 0),
  primary key (user_id, day)
);

-- TRANSLATION CACHE (holds text other users typed: never client-readable)
create table translation_cache (
  hash             text primary key,
  lang             text not null references languages,
  source_text      text not null,
  arabic           text not null,
  pronunciation    text not null,
  back_translation text,
  audio_url        text,
  phrase_id        text references phrases on delete set null,
  hits             int not null default 0,
  created_at       timestamptz not null default now()
);
-- SPEC §9 step 4: 20+ requests sends an item to the content review queue.
create index translation_cache_review_queue_idx on translation_cache (hits desc)
  where hits >= 20 and phrase_id is null;

-- ---------------------------------------------------------------------------
-- beyond spec §6: tables the spec's own behaviour requires
-- ---------------------------------------------------------------------------

-- beyond spec §6: SPEC §8 "Sync rules" — progress is recorded as append-only
-- events with client UUIDs and replayed idempotently; the client UUID primary
-- key is what makes a re-uploaded batch a no-op.
create table progress_events (
  id          uuid primary key,   -- generated on the device
  user_id     uuid not null references auth.users on delete cascade,
  type        text not null check (type in ('lesson_completed', 'step_answered', 'review_graded')),
  item_id     text not null,      -- lesson id, step id or phrase id, by type
  payload     jsonb not null default '{}',
  client_ts   timestamptz not null,
  received_at timestamptz not null default now()
);
create index progress_events_user_idx on progress_events (user_id, client_ts);

-- beyond spec §6: SPEC §13 — "lock out after 5 wrong attempts per hour" on
-- seat codes needs a record of attempts to count.
create table seat_claim_attempts (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references auth.users on delete cascade,
  ip           inet,
  success      boolean not null,
  attempted_at timestamptz not null default now()
);
create index seat_claim_attempts_user_idx on seat_claim_attempts (user_id, attempted_at desc);

-- beyond spec §6: SPEC §13 — "an audit log of content publishes and seat changes".
create table audit_log (
  id         bigint generated always as identity primary key,
  actor_id   uuid,               -- no FK: the log outlives the account
  org_id     uuid,
  action     text not null,      -- e.g. pack.publish, seat.revoke, seat.reassign
  entity     text not null,
  entity_id  text,
  detail     jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index audit_log_org_idx on audit_log (org_id, created_at desc);

-- beyond spec §6: SPEC F12 — "Delete account" signs the user out at once and
-- removes personal data within 30 days; the purge job needs a queue.
create table account_deletions (
  user_id      uuid primary key,   -- no FK: the row records the purge itself
  requested_at timestamptz not null default now(),
  purge_after  timestamptz not null default now() + interval '30 days',
  purged_at    timestamptz
);
create index account_deletions_due_idx on account_deletions (purge_after)
  where purged_at is null;

-- beyond spec §6: SPEC §13 — "help improve" stores clips "with consent
-- recorded", and SPEC §11 — a worker "must accept" what the employer will see
-- before a seat is linked. Append-only; the latest row per (user, kind) wins.
create table consents (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references auth.users on delete cascade,
  kind           text not null check (kind in ('help_improve', 'org_progress_sharing')),
  granted        boolean not null,
  policy_version text not null,
  created_at     timestamptz not null default now()
);
create index consents_user_idx on consents (user_id, kind, created_at desc);

-- ===========================================================================
-- FUNCTIONS
-- ===========================================================================

-- Membership test used by org policies. SECURITY DEFINER so the policy on
-- org_members does not recurse into itself.
create function is_org_member(p_org uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.org_members m
    where m.org_id = p_org and m.user_id = (select auth.uid())
  );
$$;

-- SPEC §11 privacy rules: an organisation sees progress only for seats it paid
-- for, and only label, lessons completed, average score, last active date and
-- certificates. This function is the ONLY path from org members to worker
-- progress; there is deliberately no org policy on lesson_progress,
-- speech_attempts, streaks or certificates.
create function org_seat_progress(p_org uuid)
returns table (
  seat_id           uuid,
  batch_id          uuid,
  worker_label      text,
  status            text,     -- unclaimed | active | inactive (7+ days)
  lessons_completed int,
  avg_score         int,
  last_active       date,
  certificates      int
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not public.is_org_member(p_org) then
    raise exception 'not_org_member' using errcode = '42501';
  end if;

  return query
  select
    s.id,
    s.batch_id,
    s.worker_label,
    case
      when s.worker_user_id is null then 'unclaimed'
      when st.last_active >= current_date - 6 then 'active'
      else 'inactive'
    end,
    (select count(*)::int
       from public.lesson_progress lp
       join public.lessons l on l.id = lp.lesson_id
      where lp.user_id = s.worker_user_id
        and lp.completed_at is not null
        and (b.track_ids = '{}' or l.track_id = any (b.track_ids))),
    (select round(avg(sa.score))::int
       from public.speech_attempts sa
      where sa.user_id = s.worker_user_id),
    st.last_active,
    (select count(*)::int
       from public.certificates c
      where c.user_id = s.worker_user_id
        and not c.revoked
        and (b.track_ids = '{}' or c.track_id = any (b.track_ids)))
  from public.seats s
  join public.seat_batches b on b.id = s.batch_id
  left join public.streaks st on st.user_id = s.worker_user_id
  where b.org_id = p_org
  order by s.worker_label nulls last, s.id;
end;
$$;

-- Atomic "take one unit if under the limit" for daily AI limits (SPEC §8, §9
-- cost controls). The caller computes p_limit from entitlements and ad
-- rewards; the conditional upsert keeps concurrent requests from overshooting.
-- Returns the new count, or null when the limit is already reached.
create function consume_usage(p_user uuid, p_day date, p_kind text, p_limit int)
returns int
language plpgsql set search_path = ''
as $$
declare
  v_count int;
begin
  if p_kind not in ('speech_checks', 'translations') then
    raise exception 'unknown usage kind: %', p_kind;
  end if;
  if p_limit <= 0 then
    return null;
  end if;

  if p_kind = 'speech_checks' then
    insert into public.usage_counters as u (user_id, day, speech_checks)
    values (p_user, p_day, 1)
    on conflict (user_id, day) do update
      set speech_checks = u.speech_checks + 1
      where u.speech_checks < p_limit
    returning u.speech_checks into v_count;
  else
    insert into public.usage_counters as u (user_id, day, translations)
    values (p_user, p_day, 1)
    on conflict (user_id, day) do update
      set translations = u.translations + 1
      where u.translations < p_limit
    returning u.translations into v_count;
  end if;

  return v_count;
end;
$$;

-- ===========================================================================
-- ROW-LEVEL SECURITY — enabled on every table
-- ===========================================================================

alter table languages           enable row level security;
alter table tracks              enable row level security;
alter table track_i18n          enable row level security;
alter table lessons             enable row level security;
alter table lesson_i18n         enable row level security;
alter table phrases             enable row level security;
alter table phrase_i18n         enable row level security;
alter table audio               enable row level security;
alter table steps               enable row level security;
alter table packs               enable row level security;
alter table phrase_variants     enable row level security;
alter table organizations       enable row level security;
alter table org_members         enable row level security;
alter table seat_batches        enable row level security;
alter table seats               enable row level security;
alter table profiles            enable row level security;
alter table lesson_progress     enable row level security;
alter table review_items        enable row level security;
alter table speech_attempts     enable row level security;
alter table saved_phrases       enable row level security;
alter table streaks             enable row level security;
alter table certificates        enable row level security;
alter table entitlements        enable row level security;
alter table purchases           enable row level security;
alter table usage_counters      enable row level security;
alter table translation_cache   enable row level security;
alter table progress_events     enable row level security;
alter table seat_claim_attempts enable row level security;
alter table audit_log           enable row level security;
alter table account_deletions   enable row level security;
alter table consents            enable row level security;

-- --- Content: readable by everyone once published. No client writes; the CMS
-- --- writes through the service role until internal admin roles exist.
create policy languages_read on languages
  for select to anon, authenticated using (true);
create policy tracks_read on tracks
  for select to anon, authenticated using (true);
create policy track_i18n_read on track_i18n
  for select to anon, authenticated using (true);
create policy lessons_read_published on lessons
  for select to anon, authenticated using (status = 'published');
create policy lesson_i18n_read_published on lesson_i18n
  for select to anon, authenticated using (
    exists (select 1 from lessons l where l.id = lesson_id and l.status = 'published'));
create policy steps_read_published on steps
  for select to anon, authenticated using (
    exists (select 1 from lessons l where l.id = lesson_id and l.status = 'published'));
create policy phrases_read_published on phrases
  for select to anon, authenticated using (status = 'published');
create policy phrase_i18n_read_published on phrase_i18n
  for select to anon, authenticated using (
    exists (select 1 from phrases p where p.id = phrase_id and p.status = 'published'));
create policy audio_read_published on audio
  for select to anon, authenticated using (
    exists (select 1 from phrases p where p.id = phrase_id and p.status = 'published'));
create policy packs_read_published on packs
  for select to anon, authenticated using (published_at is not null and published_at <= now());
-- phrase_variants: no policy. Scoring data, read by Edge Functions only.

-- --- User tables: own rows only.
create policy profiles_select_own on profiles
  for select to authenticated using (user_id = (select auth.uid()));
create policy profiles_insert_own on profiles
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy profiles_update_own on profiles
  for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy lesson_progress_own on lesson_progress
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy review_items_own on review_items
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy saved_phrases_own on saved_phrases
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy streaks_own on streaks
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Append-only from the client: select and insert, never update or delete.
create policy progress_events_select_own on progress_events
  for select to authenticated using (user_id = (select auth.uid()));
create policy progress_events_insert_own on progress_events
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy consents_select_own on consents
  for select to authenticated using (user_id = (select auth.uid()));
create policy consents_insert_own on consents
  for insert to authenticated with check (user_id = (select auth.uid()));

-- --- Server-written, user-readable: scores, certificates, access and limits.
create policy speech_attempts_select_own on speech_attempts
  for select to authenticated using (user_id = (select auth.uid()));
create policy certificates_select_own on certificates
  for select to authenticated using (user_id = (select auth.uid()));
create policy entitlements_select_own on entitlements
  for select to authenticated using (user_id = (select auth.uid()));
create policy purchases_select_own on purchases
  for select to authenticated using (user_id = (select auth.uid()));
create policy usage_counters_select_own on usage_counters
  for select to authenticated using (user_id = (select auth.uid()));
create policy account_deletions_select_own on account_deletions
  for select to authenticated using (user_id = (select auth.uid()));

-- --- Organisations: members read their own org; all changes go through the
-- --- /org/* Edge Functions so they are validated and audited.
create policy organizations_member_read on organizations
  for select to authenticated using (is_org_member(id));
create policy org_members_member_read on org_members
  for select to authenticated using (is_org_member(org_id));
create policy seat_batches_member_read on seat_batches
  for select to authenticated using (is_org_member(org_id));
create policy seats_member_read on seats
  for select to authenticated using (
    exists (select 1 from seat_batches b where b.id = batch_id and is_org_member(b.org_id)));
create policy seats_worker_read on seats
  for select to authenticated using (worker_user_id = (select auth.uid()));

-- translation_cache, seat_claim_attempts, audit_log: no policies (service role only).

-- ===========================================================================
-- GRANTS — explicit, least privilege. RLS above filters rows; grants below
-- decide which statements and columns the client roles may use at all.
-- ===========================================================================

revoke all on all tables in schema public from anon, authenticated;
revoke all on all functions in schema public from public, anon, authenticated;

grant usage on schema public to anon, authenticated, service_role;
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;

grant select on languages, tracks, track_i18n, lessons, lesson_i18n,
                phrases, phrase_i18n, audio, steps, packs
  to anon, authenticated;

-- profiles: org_seat_id is not client-writable.
grant select on profiles to authenticated;
grant insert (user_id, display_name, lang, job, country, reminder_time) on profiles to authenticated;
grant update (display_name, lang, job, country, reminder_time) on profiles to authenticated;

grant select, insert, update, delete on lesson_progress, review_items, saved_phrases, streaks
  to authenticated;
grant select, insert on progress_events, consents to authenticated;
grant select on speech_attempts, certificates, entitlements, purchases,
                usage_counters, account_deletions
  to authenticated;

grant select on organizations, org_members, seat_batches to authenticated;
-- seats: worker_user_id stays hidden from the dashboard.
grant select (id, batch_id, code, worker_label, claimed_at) on seats to authenticated;

grant execute on function is_org_member(uuid) to authenticated;
grant execute on function org_seat_progress(uuid) to authenticated;

-- ===========================================================================
-- SEED — reference rows the app and CMS both assume
-- ===========================================================================

insert into languages (code, name_native, script, rtl) values
  ('ur', 'اردو',    'Arab', true),
  ('hi', 'हिन्दी',   'Deva', false),
  ('bn', 'বাংলা',   'Beng', false),
  ('en', 'English', 'Latn', false);

insert into tracks (id, slug, icon, sort, is_free) values
  ('survival',     'survival',     'lifebuoy',  0, true),
  ('driver',       'driver',       'car',       1, false),
  ('construction', 'construction', 'hard-hat',  2, false),
  ('domestic',     'domestic',     'home',      3, false),
  ('shop',         'shop',         'store',     4, false);
