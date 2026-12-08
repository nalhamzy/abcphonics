# Yalla Khaleeji — Supabase backend

Postgres schema, row-level security and Edge Functions for the app and the web
dashboard. Section numbers (§) refer to `../SPEC.md`.

## Layout

```
migrations/20261208000000_init.sql   §6 schema, RLS on every table, grants, seed rows
tests/supabase_stubs.sql             test only: auth.users, auth.uid(), API roles
tests/rls_test.sql                   RLS assertions (raise on failure)
tests/run.sh                         applies stubs + migrations + tests to a scratch database
functions/_shared/                   pure TypeScript shared by all functions, with *_test.ts
  arabic.ts         §9 normalisation and the dialect equivalence table
  scoring.ts        §9 score formula, bands, word feedback
  entitlements.ts   §10 full-access rule and daily limit matrix
  seat_codes.ts     §13 8-character Crockford base32 seat codes
  sync.ts           §8 idempotent replay of progress events
  errors.ts         {error: {code, message_key}} responses, CORS
  providers.ts      Translator / Scorer / Stt / Tts interfaces (types only)
  supabase.ts       service client, request auth, entitlement + usage loading
functions/me-entitlements/           GET  /me/entitlements
functions/speech-check/              POST /speech/check (whisper.ts = the Stt provider)
```

Each function is `handler.ts` (logic with injected dependencies, unit-tested
with fakes) plus a thin `index.ts` that wires Supabase and the providers.

## Access model

- Content tables are readable by anyone once published; nothing in the client
  can write them.
- Users read and write only their own rows (`profiles`, `lesson_progress`,
  `review_items`, `saved_phrases`, `streaks`); `progress_events` and `consents`
  are append-only.
- Scores, certificates, entitlements, purchases and usage counters are
  read-only to their owner and written only by Edge Functions.
- Organisation members read their own org, batches and seats. Worker progress
  reaches them only through `org_seat_progress(org)`, which returns the §11
  fields and nothing else.
- `translation_cache`, `phrase_variants`, `seat_claim_attempts` and `audit_log`
  are service-role only.
- The migration revokes Supabase's default table grants and grants back only
  what each role needs, so a missing policy fails closed.

## Tables beyond SPEC §6

| Table | Required by |
|---|---|
| `progress_events` | §8 sync rules: append-only events keyed by client UUID |
| `seat_claim_attempts` | §13: lockout after 5 wrong seat codes per hour |
| `audit_log` | §13: audit log of content publishes and seat changes |
| `account_deletions` | F12: purge personal data within 30 days |
| `consents` | §13 "help improve" opt-in, §11 worker accepts what the employer sees |

Also added: `consume_usage()` (atomic daily-limit counter), `is_org_member()`.

## Running the tests

SQL (needs a Postgres 15+ superuser connection; creates and drops a scratch database):

```bash
PGHOST=127.0.0.1 PGPORT=5432 PGUSER=postgres supabase/tests/run.sh
```

TypeScript (Deno 2):

```bash
cd supabase/functions && deno fmt --check && deno lint && deno check . && deno test
```

## Function configuration

Set with `supabase secrets set`; nothing secret lives in the repository.

| Variable | Used by | Meaning |
|---|---|---|
| `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` | all | injected by the platform |
| `WHISPER_URL`, `WHISPER_TOKEN` | speech-check | the speech-to-text service (contract in `speech-check/whisper.ts`) |
| `USAGE_DAY_TZ` | all | zone in which daily limits reset; default `Asia/Dubai` |

## Not built yet

- §8 endpoints: `/content/catalog`, `/content/pack`, `/translate`, `/stt`,
  `/progress/sync` (the reducer exists in `sync.ts`), `/billing/verify`,
  `/billing/rtdn`, `/ads/reward`, `/org/claim`, `/certificates/issue`,
  `/verify/c/{id}`, `/org/*`, `/account/delete`.
- Play Integrity and per-IP rate limits (§13); `pg_cron` jobs (account purge,
  usage counter clean-up); storage buckets and their policies.
- CMS roles: content is written through the service role until internal admin
  roles exist.
- The "help improve" clip bucket; speech-check never stores audio.
- Keeping an organisation's history after a worker leaves a seat (§11) needs a
  snapshot that §6 has no columns for.
