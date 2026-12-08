# Yalla Khaleeji

Spoken Gulf Arabic for migrant workers, taught in Urdu, Hindi and Bangla and organised by job. Android first (Flutter), Supabase backend.

- **`SPEC.md`** — the v1 specification (Markdown conversion of `docs/Yalla_Khaleeji_App_Specification.pdf`).
- **`docs/spec-review.md`** — review of the spec: decisions needed, risks, gaps, and the interpretations made in the code.

## Layout

```
app/        Flutter app (Android, min SDK 26)
supabase/   Postgres schema + row-level security, Edge Functions (see supabase/README.md)
docs/       Spec PDF and spec review
```

The web app (business dashboard and admin CMS, SPEC §11 and §14) is not started.

## Status

This is the foundation plus a walking skeleton: a learner can go through onboarding, take a lesson with all seven exercise types, and see their streak, entirely offline.

| Area | State |
|---|---|
| Onboarding (language, job, country, first phrase, reminder time) | Built. The first phrase uses the self-rated fallback until the speech check exists. |
| Localisation in en, ur, hi, bn with RTL and per-script fonts | Built. **The ur, hi and bn strings are drafts and need native review** (SPEC §12). |
| Five tabs, lesson player, paywall screen | Built. Say it and the paywall show their "not available" state; no purchases yet. |
| Local database, pack format and import, progress events | Built. Content comes from a bundled one-lesson dev seed (`app/assets/seed/`), not from downloaded packs. |
| Streaks, review scheduling, access rules, today's lesson | Logic built and tested. No review session screen yet. |
| Supabase schema, RLS, scoring, entitlements, seat codes, sync reducer | Built and tested against local Postgres and Deno. Not deployed to a Supabase project. |
| `/me/entitlements`, `/speech/check` | Handlers written and unit-tested with fakes. Never run against a real project or speech service. |
| Audio | Playback code is wired (`just_audio`, 0.75× slow mode) but there are no recordings yet, so play buttons are disabled. |
| Mic recording, Say it for me, billing, ads, reminders, certificates, business dashboard, CMS, analytics SDKs | Not started (sprints 3–5). |

## App

```bash
cd app
flutter pub get
flutter run
```

Without backend configuration the app runs fully offline. To connect it to a Supabase project:

```bash
flutter run --dart-define=SUPABASE_URL=https://<project>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<key>
```

Checks:

```bash
flutter analyze
flutter test
```

After changing `lib/data/db/app_database.dart` or an ARB file, regenerate:

```bash
dart run build_runner build
flutter gen-l10n
```

Structure of `app/lib`:

```
domain/     Pure Dart rules: review, streak, access, today's lesson, steps, pack format, events
data/       drift database, settings, audio, dev seed, Riverpod providers
core/       Theme, router, bidi helpers, analytics interface, backend bootstrap
features/   One folder per screen group
l10n/       ARB files (source of truth) and generated localisations
```

## Backend

See `supabase/README.md`.
