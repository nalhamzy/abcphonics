# Yalla Khaleeji — App Specification for Implementation

Dec 8, 2026 · Ali

> This is the Markdown conversion of `docs/Yalla_Khaleeji_App_Specification.pdf`. The PDF is authoritative if the two ever differ. Section numbers were added to the headings so the spec's own cross-references ("section 9" etc.) resolve.

---

## 1. Overview

Yalla Khaleeji (working name) is an Android app that teaches spoken Gulf Arabic to migrant workers in their own language, organised by job. v1 ships in Urdu, Hindi and Bangla, with four job tracks, native-speaker audio, speech practice and a "Say it for me" translator. Product strategy and validation are in the separate plan doc. This doc covers what to build.

**v1 goals:**

1. A new user hears and speaks their first useful Gulf Arabic phrase within 60 seconds of opening the app.
2. 20% of new users are still active on day 7.
3. 2% of active users buy the lifetime unlock or a weekly pass.
4. 3+ businesses run paid pilots through the business dashboard.

**In scope for v1:**

- Android app (Flutter), with the interface in Urdu, Hindi, Bangla and English
- 60 lessons and 650 phrases: Survival core plus Driver, Construction, Domestic worker, and Shop/Restaurant tracks
- Native audio at normal and slow speed, and pronunciation written in the learner's own script
- Speak and check (pronunciation feedback)
- Say it for me: text or voice in the learner's language → Gulf Arabic text, pronunciation spelling and audio
- Offline phrasebook and downloadable lesson packs
- Streaks, reminders and a shareable certificate
- Google Play Billing (lifetime unlock and weekly pass) and rewarded ads
- Web business dashboard: seats, invites, progress, certificates
- Admin content system for lessons, phrases, audio and translations

**Not in v1:** iOS, the AI role-play bot, country dialect packs, Malayalam, Nepali and other languages, the English premium tier, writing and reading Arabic script, social features or leaderboards.

**Glossary:**

| Term | Meaning |
|---|---|
| Gulf Arabic | Spoken dialect of the GCC states (also called Khaleeji), as opposed to formal Modern Standard Arabic |
| Pronunciation spelling | The Arabic phrase written in the learner's own script so they can read it aloud (for example in Bangla or Devanagari letters) |
| Track | A set of lessons for one job, such as Driver |
| Phrase | The smallest unit of content: Arabic text, pronunciation spellings, translations and audio |
| Seat | One worker licence bought by a business |

---

## 2. Users and jobs to be done

The primary user is a blue-collar worker on a cheap Android phone with limited data. They may read their own language only slowly and can't read Arabic. Every screen must work through icons, audio and very short text.

| Persona | Profile | Main job to be done | Design implication |
|---|---|---|---|
| Rafiq, construction worker | Bangladeshi, 26, in Muscat, reads Bangla slowly, 2 GB RAM phone, prepaid data | Understand the supervisor and talk about injuries, pay and breaks | Audio first, big tap targets, Bangla pronunciation spelling, offline packs |
| Imran, driver | Pakistani, 34, in Riyadh, reads Urdu well | Follow addresses and instructions from the family, handle police checkpoints | Driver track, phrasebook search, Say it for me by voice |
| Sunita, domestic worker | Nepali or Indian, 29, lives in the employer's home, little private time | Understand Madam's requests, look after the children, ask for her day off politely | 3-minute lessons, works with earphones, private and discreet |
| Ahmed, shop assistant | Indian, 22, in Dubai, reads Hindi and English | Talk to customers about prices and stock | Shop/Restaurant track, speaking practice |
| Fatima, HR or recruitment officer | Business buyer at an employer or recruitment office | Assign training, see progress, prove readiness | Web dashboard, invite codes, certificates |

**Constraints every engineer must respect:**

- Minimum Android 8.0 (API 26). Target devices are 2 GB RAM phones with 16 GB storage.
- APK under 40 MB. Each lesson pack under 8 MB.
- Everything except Say it for me, speech checks and purchases works offline.
- No email required. Sign-up by phone number with an OTP, or skip sign-up entirely and use an anonymous account.
- Every instruction can be heard as well as read. A speaker icon on each instruction plays it in the learner's language.
- Neutral, respectful tone. No content that mocks workers or employers.

---

## 3. App structure

The app has a one-time onboarding, five bottom tabs, and two full-screen flows that open on top of any tab: the lesson player and the paywall.

**Diagram — Five tabs hold the app; lessons and the paywall open full-screen on top** (v1 Android app · screens and navigation)

```
Onboarding, first open only
  Language → Job → Country → First phrase → Reminder
                                                │
                                                ▼
Bottom navigation, 5 tabs
┌───────────────┬───────────────┬───────────────┬───────────────┬────────────────┐
│ Home          │ Learn         │ Say it        │ Phrasebook    │ Profile        │
│ Today's lesson│ Track map     │ Type or speak │ Categories    │ Settings       │
│ Review        │ Lesson list   │ Result card   │ Search        │ Upgrade        │
│ Streak and    │ Certificate   │ Show big text │ My phrases    │ Company code   │
│ goal          │               │               │               │ Storage        │
│               │               │               │               │ Delete account │
└──────┬────────┴──────┬────────┴──────┬────────┴───────────────┴───────┬────────┘
       │               │ open lesson   │ limit reached                  │ Upgrade
       ▼               ▼               ▼                                ▼
┌──────────────────────────────┐ ┌───────────────────────────────────────────────┐
│ Lesson player                │ │ Paywall                                       │
│ Steps, speak and check,      │ │ Locked lesson, daily limit reached, or Upgrade│
│ finish                       │ │                                               │
└──────────────────────────────┘ └───────────────────────────────────────────────┘
```

*app structure · onboarding, 5 tabs, 2 full-screen flows*

Lessons open from Home or Learn. The paywall opens from Say it when a daily limit runs out, from a locked lesson, or from Profile → Upgrade. A floating Say it button is also available on Home and Phrasebook.

---

## 4. Core user flows

**Flow A. First open and onboarding** (target: under 60 seconds to the first spoken phrase, no sign-up wall).

1. Splash screen shows the logo while the language is detected from the phone's locale.
2. **Choose language:** four large cards (اردو, हिन्दी, বাংলা, English), each with a native-voice audio prompt. The interface switches immediately.
3. **Choose job:** five icon cards (Driver, Construction, Domestic worker, Shop/Restaurant, Other). "Other" uses the Survival core only.
4. **Choose country:** Oman, Saudi Arabia, UAE, Kuwait, Qatar, Bahrain, or "Not yet, going soon". This sets reminders, country tips and analytics.
5. **First phrase:** "As-salamu alaykum" with audio, pronunciation spelling and translation. The user taps the mic and says it, gets green feedback, and sees confetti.
6. **Daily reminder:** pick a time (default 21:00 local), then grant the notification permission.
7. **Home.** An anonymous account is created silently. Saving progress with a phone OTP is offered after lesson 3.

**Flow B. Daily lesson** (3–5 minutes, 8–12 steps).

1. Home shows Today's lesson card. Tap Start.
2. **Situation intro:** one illustrated scene and a one-sentence context, spoken in the learner's language.
3. **Listen:** the dialogue plays line by line. Each line shows Arabic text (optional, off by default), pronunciation spelling and translation, with play and slow-play buttons.
4. **Practice steps**, mixed: listen and choose the meaning; listen and choose the reply; speak and check; put the phrase pieces in order (tapping pronunciation-spelling tiles); a final role-play where the user says their part of the dialogue.
5. **Finish:** shows phrases learned, the streak, and a share card. The next lesson unlocks.
6. Mistakes are queued for review in the next session (spaced repetition).

**Flow C. Speak and check.**

1. The user holds the mic button, up to 6 seconds of recording.
2. On release, audio is uploaded (16 kHz mono Opus) to `/speech/check` along with the phrase ID.
3. The result shows within 2.5 seconds at p90:
   - **Green** (score of 75 or more): "A Gulf Arabic speaker would understand you."
   - **Amber** (50–74): the word that differed is highlighted and its slow audio plays automatically.
   - **Red** (under 50): "Listen once more and try again."
4. With no connection, the step offers "Listen and repeat" as a self-rated fallback.
5. Free users get 15 checks a day. A rewarded ad adds 15 more. Unlocked users get unlimited checks.

**Flow D. Say it for me.**

1. From the Home tab button or the floating button, the user types or holds the mic and speaks in their own language.
2. The phrase cache is checked first. A match returns the human-reviewed phrase with recorded audio.
3. Otherwise `/translate` returns Gulf Arabic, pronunciation spelling, a back-translation, and synthetic speech audio.
4. The result card has Play, Slow, Save to my phrases, and Show big text (full screen, so the user can show it to the other person).
5. Free users get 10 a day. Unlocked users get 100 a day as a fair-use limit.

**Flow E. Upgrade.**

1. The paywall appears when the user hits a locked lesson, runs out of speech checks or Say it for me uses, or opens Profile → Upgrade.
2. Two options, with prices from Google Play in local currency: Lifetime (highlighted) and 7-day pass. The paywall also offers "Watch an ad for 1 free lesson".
3. Purchase goes through Google Play Billing. The server verifies the token and grants the entitlement, and the content unlocks immediately.
4. **Business seat:** Profile → "I have a company code" → enter the 8-character code. The server assigns a seat and grants full access while the seat is active.

---

## 5. Feature specifications

Each feature lists its requirements and the acceptance criteria QA will test against. "AC" means acceptance criterion.

### F1. Onboarding and settings

- Language, job and country are chosen as in Flow A, and can be changed later in Profile → Settings.
- The interface language and the explanation language are the same setting in v1.
- AC: changing the language re-renders every screen with no restart. All strings come from ARB localisation files, with no hard-coded text.
- AC: a first-time user reaches the first speak step in 60 seconds or less on a 2 GB device (measured in usability tests with 5 users).

### F2. Home

- Cards, top to bottom: streak and daily goal ring; Today's lesson (the next unfinished lesson in the user's track, with Survival core lessons mixed in every third day); Review (when 5 or more items are due); Say it for me button; Track map entry; Phrasebook entry.
- Bottom navigation: Home, Learn (track map), Say it, Phrasebook, Profile.
- AC: Home loads from the local database in under 300 ms with no network.

### F3. Lesson player

- A lesson is an ordered list of steps (types in section 6). It shows a progress bar and an exit button that confirms before closing.
- Audio playback uses `just_audio`, with slow mode at 0.75× recorded audio (a separate slow recording where available, otherwise time-stretched).
- An Arabic-script toggle shows or hides Arabic text under the pronunciation spelling. The default is off.
- AC: the lesson resumes at the same step after the app is killed.
- AC: lesson completion is saved locally first, then synced. It is never lost offline.

### F4. Exercise types (v1)

| Type | User does | Scoring |
|---|---|---|
| `listen_intro` | Listens to the dialogue line by line | None |
| `listen_choose_meaning` | Hears Arabic audio, picks 1 of 3 translations | Right or wrong |
| `listen_choose_reply` | Hears a line, picks the right reply audio or text | Right or wrong |
| `speak` | Says the phrase | Speech score (section 9) |
| `build_phrase` | Taps pronunciation-spelling tiles in order | Right or wrong, 2 tries |
| `roleplay` | Says their part of a 2–4 line dialogue, prompted by the other side's audio | Average speech score |
| `culture_tip` | Reads or listens to one tip (for example, how to address an older man) | None |

- AC: each type has an offline fallback. `speak` and `roleplay` become self-rated "I said it" or "Again".

### F5. Speak and check

- Hold to record, with a waveform animation and a 6-second cap. Requests microphone permission on first use, with an explanation screen first.
- Behaviour as in Flow C. Scoring rules are in section 9.
- AC: p90 time from release to result is 2.5 seconds or less on a 4G connection.
- AC: audio is not stored on the server after scoring unless the user opted in to "help improve" (default off).

### F6. Say it for me

- Text input with the system keyboard. Voice input runs speech-to-text in the learner's language (Urdu, Hindi or Bangla).
- Output: Gulf Arabic text, pronunciation spelling in the user's script, a back-translation in the user's language (so they can check the meaning), audio, and a safety note when relevant (for example, medical or police situations: "Show this to the person").
- Content filter: refuses insults, sexual content and threats with a polite message.
- AC: a cache hit returns in under 300 ms. A fresh translation returns at p90 in 3.5 seconds or less.
- AC: saved phrases appear in Phrasebook → My phrases and play offline (audio downloaded when saved).

### F7. Phrasebook

- Categories: Emergency, Police and ID, Hospital and pharmacy, Salary and bank, Housing, Transport, Phone and SIM, Numbers and money, Shopping, Polite phrases, plus My phrases.
- Search works in the user's language and in Latin-letter pronunciation, offline (SQLite full-text search).
- AC: the whole Survival phrasebook (250 phrases plus audio) works in airplane mode after the first install pack downloads.

### F8. Review (spaced repetition)

- Uses the SM-2-lite schedule: intervals of 1, 3, 7, 14 and 30 days. A wrong answer resets the item to 1 day.
- A review session is 10 items mixed from listen, speak and build exercises.
- AC: items due are calculated locally and survive reinstall when the account is synced.

### F9. Streaks, goals and reminders

- Daily goal: 1 lesson or 1 review (default). A streak freeze is earned every 7 days, holding up to 2.
- Local notification at the chosen time, in the user's language, with a phrase of the day.
- AC: no more than 1 reminder a day. Reminders stop after 7 ignored days and resume when the user returns.

### F10. Certificate

- Earned when a track is completed with an average speech score of 70 or more.
- A PDF and image with the name the user enters, the track, the date and a QR code linking to `verify.yallakhaleeji.app/c/{id}`.
- AC: the verification page shows the name, track, date and status (valid or revoked).

### F11. Downloads and storage

- The install includes the UI and onboarding. The Survival core pack downloads after onboarding on Wi-Fi or with permission. Track packs download on demand.
- Profile → Storage lists packs with sizes and a delete option.
- AC: an interrupted download resumes. A corrupted pack is detected by checksum and downloaded again.

### F12. Account and profile

- An anonymous account by default (Supabase anonymous sign-in). Upgrading to a phone OTP account keeps all progress.
- Profile shows: name (optional), language, job, country, progress stats, entitlement status, company code, storage, privacy settings, delete account.
- AC: "Delete account" removes personal data within 30 days and signs the user out immediately (a Google Play requirement).

---

## 6. Content model and database schema

Content is authored once in Postgres, published as versioned, read-only packs, and mirrored into SQLite on the device. User progress is written locally first and synced to Postgres.

**Content hierarchy:** Track → Lesson → Step → Phrase. A phrase can be reused across lessons and the phrasebook. Each phrase has one Arabic source, one pronunciation spelling and translation per learner language, and two or more audio files.

```sql
-- CONTENT (authored in admin CMS, published to packs)
create table languages (code text primary key, name_native text, script text, rtl boolean); -- ur, hi, bn, en

create table tracks (id text primary key, slug text unique, icon text, sort int, is_free boolean default false);

create table track_i18n (track_id text references tracks, lang text references languages, title text, description text, primary key (track_id, lang));

create table lessons (id text primary key, track_id text references tracks, sort int, scene_image text, is_free boolean default false, status text check (status in ('draft','review','published')));

create table lesson_i18n (lesson_id text references lessons, lang text, title text, situation text, primary key (lesson_id, lang));

create table phrases (
  id text primary key,
  arabic text not null,               -- Gulf Arabic, Arabic script, with diacritics where needed
  latin text not null,                -- Latin-letter pronunciation, used for search and English UI
  gender_form text,                   -- m / f / neutral (addressee)
  category text,                      -- phrasebook category or null
  tags text[],
  status text check (status in ('draft','review','published'))
);

create table phrase_i18n (
  phrase_id text references phrases, lang text references languages,
  translation text not null,          -- meaning in the learner's language
  pronunciation text not null,        -- Arabic sounds in the learner's script
  note text,                          -- usage or culture tip
  reviewed_by uuid, reviewed_at timestamptz,
  primary key (phrase_id, lang)
);

create table audio (
  id uuid primary key, phrase_id text references phrases,
  voice text check (voice in ('male','female')), speed text check (speed in ('normal','slow')),
  source text check (source in ('studio','tts')), url text, duration_ms int, sha256 text
);

create table steps (
  id text primary key, lesson_id text references lessons, sort int,
  type text check (type in ('listen_intro','listen_choose_meaning','listen_choose_reply','speak','build_phrase','roleplay','culture_tip')),
  payload jsonb not null              -- phrase ids, distractor ids, dialogue lines, speaker roles
);

create table packs (id text primary key, track_id text, lang text, version int, url text, size_bytes int, sha256 text, published_at timestamptz);

-- USERS AND PROGRESS
create table profiles (
  user_id uuid primary key references auth.users, display_name text, lang text, job text, country text,
  reminder_time time, created_at timestamptz default now(), org_seat_id uuid
);

create table lesson_progress (user_id uuid, lesson_id text, completed_at timestamptz, best_score int, attempts int, primary key (user_id, lesson_id));

create table review_items (user_id uuid, phrase_id text, due_at date, interval_days int, ease real, lapses int, primary key (user_id, phrase_id));

create table speech_attempts (id uuid primary key, user_id uuid, phrase_id text, score int, band text, created_at timestamptz); -- no audio stored

create table saved_phrases (id uuid primary key, user_id uuid, source_text text, arabic text, pronunciation text, translation_back text, audio_url text, created_at timestamptz);

create table streaks (user_id uuid primary key, current int, longest int, freezes int, last_active date);

create table certificates (id text primary key, user_id uuid, track_id text, name_on_cert text, avg_score int, issued_at timestamptz, revoked boolean default false);

-- MONEY AND BUSINESS
create table entitlements (user_id uuid, kind text check (kind in ('lifetime','week_pass','org_seat')), source_ref text, starts_at timestamptz, ends_at timestamptz, primary key (user_id, kind, source_ref));

create table purchases (id uuid primary key, user_id uuid, product_id text, purchase_token text unique, state text, raw jsonb, created_at timestamptz);

create table usage_counters (user_id uuid, day date, speech_checks int default 0, translations int default 0, ad_rewards int default 0, primary key (user_id, day));

create table organizations (id uuid primary key, name text, country text, billing_email text, created_at timestamptz);

create table org_members (org_id uuid references organizations, user_id uuid, role text check (role in ('owner','admin','viewer')), primary key (org_id, user_id));

create table seat_batches (id uuid primary key, org_id uuid references organizations, seats int, track_ids text[], starts_at date, ends_at date, invoice_ref text);

create table seats (id uuid primary key, batch_id uuid references seat_batches, code text unique, worker_user_id uuid, worker_label text, claimed_at timestamptz);

-- ACCEPTED VARIANTS for speech scoring
create table phrase_variants (phrase_id text references phrases, arabic text, primary key (phrase_id, arabic));

-- TRANSLATION CACHE
create table translation_cache (hash text primary key, lang text, source_text text, arabic text, pronunciation text, back_translation text, audio_url text, phrase_id text, hits int default 0, created_at timestamptz);
```

**Row-level security:** users can read and write only their own rows in the user tables. Content tables are readable by everyone once published. Organisation members see only aggregated progress for workers holding their seats (see section 11).

**Pack format:** a zip with `manifest.json` (track, language, version, checksums), `content.json` (lessons, steps, phrases and their translations in that language) and an `audio/` folder of Opus files at 32 kbps. The app imports the pack into SQLite tables that mirror the content tables.

---

## 7. System architecture

The app runs from its local database and only calls the backend to sync, download packs, or use a paid or AI feature. Supabase is the single backend, and all third-party calls go through its Edge Functions, so no secret keys ship in the app.

**Diagram — Offline-first app; AI, money and seats run in Edge Functions** (v1 system architecture)

```
┌──────────────────────────┐          ┌───────────────────────────┐          ┌──────────────────────────┐
│ Android app (Flutter)    │          │ Supabase backend          │          │ External services        │
│                          │          │                           │          │                          │
│ Screens, lesson player   │── auth ─▶│ Auth: anonymous, phone OTP│          │ Whisper speech service   │
│ SQLite offline DB        │◀─ sync ─▶│ Postgres + row security   │          │ LLM API (translate)      │
│ Audio packs (Opus)       │◀─ packs ─│ Storage + CDN: packs      │          │ Azure neural voices      │
│ Play Billing, AdMob SDK  │── API ──▶│ Edge Functions            │◀─ calls ▶│ Google Play Dev API      │
│                          │          │                           │          │ AdMob reward checks      │
└──────────────────────────┘          └─────────────▲─────────────┘          └──────────────────────────┘
                                                    │ admin and org API
                                      ┌─────────────┴─────────────┐
                                      │ Web app (Next.js)         │
                                      │ Business dashboard +      │
                                      │ admin CMS                 │
                                      └───────────────────────────┘
```

*system architecture · app, Supabase, external services, web*

Analytics (PostHog and Firebase) and crash reporting (Crashlytics) are called straight from the app and aren't shown. Environments are `dev`, `staging` and `prod`, each with its own Supabase project, Play track and CDN bucket.

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.x (Dart), Riverpod, go_router, drift (SQLite), just_audio, record, in_app_purchase, google_mobile_ads, flutter_local_notifications |
| Backend | Supabase: Postgres 15, Auth, Storage, Edge Functions (Deno/TypeScript), pg_trgm, pg_cron |
| Speech | Whisper-large-v3-turbo on a GPU host (for example Modal or RunPod) behind an internal HTTPS endpoint |
| Language AI | Hosted LLM API with JSON output and a fixed system prompt (section 9) |
| Voices | Azure AI Speech neural voices (Saudi and Emirati Arabic) for non-studio audio |
| Web | Next.js on Vercel for the business dashboard and admin CMS |
| Ops | GitHub Actions, Fastlane to Google Play, Sentry for the web app and functions, Crashlytics for the app |

---

## 8. Backend API and edge functions

Most reads and writes go straight to Supabase (PostgREST), protected by row-level security. Anything that costs money, calls AI, or grants access runs in Supabase Edge Functions (TypeScript, Deno). Every function checks the user's token, applies daily limits from `usage_counters`, and returns errors in the form `{error: {code, message_key}}`.

| Method | Path | Auth | Purpose |
|---|---|---|---|
| GET | `/content/catalog?lang=bn` | Public | List of tracks, lessons and pack URLs with versions and checksums |
| GET | `/content/pack/{track}/{lang}` | Public (signed URL) | Redirect to the CDN pack zip |
| POST | `/speech/check` | User | Score a spoken attempt against a phrase |
| POST | `/translate` | User | Say it for me: translation, pronunciation spelling, back-translation, audio |
| POST | `/stt` | User | Speech-to-text in the learner's language, for voice input to Say it for me |
| POST | `/progress/sync` | User | Upload a batch of local progress events, receive server state |
| POST | `/billing/verify` | User | Verify a Google Play purchase token and grant the entitlement |
| POST | `/billing/rtdn` | Google Pub/Sub | Real-time developer notifications: refunds, expiries |
| POST | `/ads/reward` | User + AdMob server-side verification | Grant an ad reward after the SSV callback |
| GET | `/me/entitlements` | User | Current access, limits remaining today |
| POST | `/org/claim` | User | Claim a business seat with a company code |
| POST | `/certificates/issue` | User | Issue a certificate if the track is complete and the score is 70+ |
| GET | `/verify/c/{id}` | Public | Certificate verification page data |
| GET/POST | `/org/*` | Org member | Dashboard API (section 11) |
| POST | `/account/delete` | User | Schedule deletion of personal data |

**Example: `/speech/check`**

```jsonc
// request (multipart): audio = <opus 16 kHz mono, ≤ 6 s>, phrase_id = "ph_0412", lang = "bn"
{
  "score": 82,
  "band": "green",
  "heard": "شلونك",
  "word_feedback": [{"word_index": 0, "ok": true}, {"word_index": 1, "ok": true}],
  "limits": {"speech_checks_left": 11}
}
```

**Example: `/translate`**

```jsonc
// request
{ "text": "আমার মাথা ব্যথা করছে", "lang": "bn", "addressee": "m" }
// response
{
  "arabic": "راسي يعورني",
  "pronunciation": "রাসি ইয়াওরনি",
  "latin": "raasi yʿawwirni",
  "back_translation": "আমার মাথা ব্যথা করছে",
  "audio_url": "https://cdn.../tts/ab12.opus",
  "source": "cache_reviewed | ai",
  "safety_note_key": "show_to_person",
  "limits": { "translations_left": 9 }
}
```

**Sync rules:** the app records progress as append-only events (`lesson_completed`, `step_answered`, `review_graded`) with client UUIDs and timestamps. The server replays them idempotently, and the latest event wins for each item. This keeps offline use safe.

---

## 9. AI and speech

Three AI jobs run on the server: Gulf-dialect translation with pronunciation spelling, speech scoring, and speech-to-text plus text-to-speech. Every model is behind an interface (`Translator`, `Scorer`, `Stt`, `Tts`) so vendors can be swapped without app changes.

### Translation (Say it for me)

1. Normalise the input text and hash it (`lang + lowercase text`). Return the cached result on a hit.
2. Search reviewed phrases with fuzzy matching (Postgres `pg_trgm` on `phrase_i18n.translation`, similarity 0.8 or higher). On a match, return the reviewed phrase and its studio audio.
3. Otherwise call the LLM with the system prompt below and a JSON-schema response format. Validate the output, then generate audio with the Azure neural voices `ar-SA-HamedNeural` (male) or `ar-AE-FatimaNeural` (female).
4. Save to `translation_cache`. Any phrase requested 20+ times goes to the content team's review queue.

```
SYSTEM PROMPT (translator)
You translate short spoken sentences from {learner_language} into natural spoken Gulf Arabic (Khaleeji),
as a worker would say it to an employer, customer, police officer or doctor in {country}.
Rules:
- Use everyday Gulf dialect, not Modern Standard Arabic. Prefer forms understood across the GCC.
- Keep it short and polite. Address the listener as {addressee_gender}.
- Write "arabic" in Arabic script with only the diacritics needed for correct pronunciation.
- Write "pronunciation" in {learner_script} using the transliteration table below, so a reader of
  {learner_language} can say it aloud. Never use Arabic script in this field.
- Write "back_translation" in {learner_language}: the meaning of your Arabic, translated back literally.
- If the input is insulting, sexual, threatening or asks for illegal help, return {"refused": true}.
- If the situation is medical, police or an emergency, set "safety_note_key": "show_to_person".
Transliteration table for {learner_script}: {table}
Return JSON only: {"arabic", "pronunciation", "latin", "back_translation", "safety_note_key"}.
```

**Transliteration tables:** the content lead maintains one table per script (Urdu, Devanagari, Bangla, Latin). Each maps every Gulf Arabic sound, including ع ح خ غ ق ج and the Gulf چ and گ sounds, to a fixed spelling convention in that script. Human-reviewed phrases always use the table. The LLM gets the same table so its output stays consistent.

### Speech scoring

1. Decode the Opus audio to 16 kHz mono PCM. Reject clips under 0.4 seconds or with no voice detected ("I couldn't hear you").
2. Transcribe with Whisper-large-v3-turbo (language `ar`), using the target phrase as the initial prompt to bias towards the expected words. Self-hosted on a GPU, or use a hosted Whisper API.
3. Normalise both texts: strip diacritics and tatweel, unify alef forms, ى→ي, ة→ه, and apply the dialect equivalence map (for example چ/ك and ي/ج variants) maintained by the content lead.
4. Compare against the target and its accepted variants (`phrase_variants`, an optional table of alternative correct forms). Take the best match.
5. Compute the score as below, where CER is the character error rate after normalisation and W is the share of target words matched exactly:

   `score = 100 × (0.6 × (1 − min(CER, 1)) + 0.4 × W)`

6. Bands: green 75 and above, amber 50–74, red under 50. Word feedback marks target words with no match.
7. **Calibration before launch:** collect 300 consented recordings from real workers (50 phrases × 6 speakers). Have two native speakers label each one understandable or not, then tune the thresholds so that green has at least 90% precision.

### Speech-to-text in the learner's language

Whisper-large-v3-turbo with language hints `ur`, `hi` or `bn`, cut to 8 seconds. The transcript is shown in an editable field before translation so the user can fix mistakes.

### Cost controls

- Daily limits for each user, enforced on the server (free: 15 speech checks and 10 translations; paid: unlimited checks within fair use and 100 translations).
- Cache text-to-speech audio by the hash of the Arabic text.
- Send alerts when daily AI spend goes over budget, and cut free-tier AI first.

---

## 10. Monetization and entitlements

Access is decided only on the server. A user has full access if they hold any active entitlement: `lifetime`, `week_pass` with a future `ends_at`, or an `org_seat` inside its batch dates. The app caches `/me/entitlements` for 24 hours so it can work offline.

| Capability | Free | Full access (lifetime, week pass, or business seat) |
|---|---|---|
| Survival core lessons | First 8 lessons | All 20 |
| Job tracks | Lesson 1 of each track | All lessons |
| Phrasebook | All categories | All, plus unlimited My phrases |
| Speech checks a day | 15, plus 15 per rewarded ad (up to 2 ads) | Unlimited (fair use 300) |
| Say it for me a day | 10, plus 5 per rewarded ad | 100 |
| Offline track packs | Survival core only | All |
| Certificate | — | Yes |
| Ads | Rewarded only, never forced | None |

**Google Play products:**

- `lifetime_unlock`: one-time, non-consumable in-app product. Launch price $2.99, with local prices set manually per country.
- `week_pass`: one-time consumable product that grants 7 days. It is deliberately not a subscription, to avoid surprise renewals. Launch price $0.49.
- Integration: Play Billing Library 7+ via the `in_app_purchase` Flutter plugin. The app sends the purchase token to `/billing/verify`, which checks it with the Google Play Developer API, writes `purchases` and `entitlements`, then acknowledges or consumes the purchase. Real-time developer notifications (via `/billing/rtdn`) revoke access on refund.
- AC: a purchase made offline is granted on reconnect. Restore purchases works after reinstall.

**Rewarded ads:** AdMob rewarded format with server-side verification (SSV) calling `/ads/reward`. Rewards are counted in `usage_counters.ad_rewards`. No banner or interstitial ads anywhere. Ads never appear in the first session or during a lesson.

**Business seats:** a business buys a seat batch by invoice (bank transfer or card payment link in v1, no in-app checkout). The admin creates the batch and the system generates single-use 8-character codes. A worker claims a seat with `/org/claim`, which creates an `org_seat` entitlement with the batch's `ends_at`. Codes can be revoked and reassigned from the dashboard.

---

## 11. Business dashboard (web)

A small web app at `business.yallakhaleeji.app` (Next.js on Vercel, same Supabase project) lets an employer or agency give out seats, track progress and download certificates. It is in English and Arabic in v1, with right-to-left layout for Arabic.

**Pages:**

1. **Sign in:** email magic link for organisation members.
2. **Overview:** seats bought, claimed and active this week. Average lessons per active worker. Certificates issued.
3. **Seats:** a table of codes, each with a worker label (set by the admin, for example "Driver – Rashid"), status (unclaimed, active, inactive 7+ days), track, lessons completed, average speech score and last active date. Actions: copy code, share code by WhatsApp link, revoke, reassign.
4. **Invite workers:** generate a printable QR sheet or a WhatsApp message in the worker's language, containing the Play Store link and a personal code.
5. **Certificates:** list, download as PDF, verify.
6. **Billing:** seat batches, their dates, invoices (PDF upload by our admin in v1), and a renewal request button.
7. **Team:** invite other organisation members with the owner, admin or viewer role.

**Privacy rules for the dashboard:**

- Organisations see progress only for seats they paid for, and only these fields: label, lessons completed, average score, last active date, certificates.
- Organisations never see Say it for me history, saved phrases, recordings, or anything the worker typed.
- When a worker claims a seat, the app shows what the employer will see, and the worker must accept before the seat is linked.
- If the worker leaves the seat (Profile → Leave company), the organisation keeps the history up to that date.

**AC:** an organisation admin can create codes for 50 workers, print the QR sheet, and see the first claims within 10 minutes of a worker entering a code.

---

## 12. Non-functional requirements

The app has to feel fast and reliable on a $100 phone with patchy data. These targets are release blockers, tested on a reference device: a 2 GB RAM Android 10 phone, such as a Samsung Galaxy A03 or Redmi A2.

| Area | Requirement | Target |
|---|---|---|
| Size | APK download (per-ABI split via Play App Bundle) | Under 40 MB |
| Size | Lesson pack per track and language | Under 8 MB (Opus at 32 kbps) |
| Speed | Cold start to Home | Under 2.5 s on the reference device |
| Speed | Step-to-step transition in a lesson | Under 150 ms |
| Speed | Speech check result (p90, 4G) | Under 2.5 s |
| Memory | Peak RAM in a lesson | Under 200 MB |
| Data | Daily use with packs already downloaded | Under 1 MB a day (speech checks are about 15 KB each) |
| Offline | Lessons, review, phrasebook, saved phrases | Fully usable offline |
| Reliability | Crash-free sessions (Firebase Crashlytics) | 99.5% or more |
| Reliability | Backend uptime (functions + database) | 99.5% monthly |
| Accessibility | Tap targets, screen reader labels, text scaling | 48 dp minimum, TalkBack labels on all controls, layouts hold at 130% font size |
| Accessibility | Contrast | WCAG AA (4.5:1 for body text) |

**Localisation and scripts:**

- UI strings live in Flutter ARB files for `en`, `ur`, `hi` and `bn`, translated by native speakers. There is no machine-translated UI text.
- Urdu and Arabic are right-to-left. Use Flutter's `Directionality` and mirrored icons. Mixed-direction lines (an Arabic phrase inside a Bangla sentence) need Unicode bidi isolation.
- Fonts, bundled and subset to the characters needed: Noto Nastaliq Urdu, Noto Sans Devanagari, Noto Sans Bengali, Noto Naskh Arabic.
- Numbers display in the user's script where conventional (Bangla and Devanagari numerals are optional, set in Settings).

**Compatibility:** Android 8.0 (API 26) and up, phones only in v1 (tablet layout just scales up). Target the latest Play target API level required at launch.

---

## 13. Analytics, privacy and security

Track only what's needed to measure the v1 goals: retention, lesson completion, speech success and conversion. Never send personal content (typed text, audio or saved phrases) to analytics.

**Analytics events** (PostHog, with Firebase Analytics for Play attribution). Every event carries `lang`, `job`, `country`, `app_version`, `entitlement`, and `org` (true or false).

| Event | Properties | Used for |
|---|---|---|
| `onboarding_step` | `step`, `duration_ms` | Drop-off in onboarding |
| `first_phrase_spoken` | `score`, `seconds_since_install` | The 60-second goal |
| `lesson_started` / `lesson_completed` | `lesson_id`, `track`, `duration_s`, `avg_score` | Completion, lesson quality |
| `step_answered` | `type`, `correct`, `attempt` | Hard steps |
| `speech_checked` | `phrase_id`, `band`, `score`, `latency_ms`, `offline_fallback` | Scoring quality, speed |
| `say_it_used` | `input_mode`, `source` (cache or AI), `latency_ms`, `refused` | Usage, cache hit rate |
| `phrase_saved` / `phrase_shared` | `phrase_id` or `custom`, `channel` | Virality |
| `paywall_viewed` | `trigger` | Conversion funnel |
| `purchase_completed` | `product_id`, `price_micros`, `currency` | Revenue |
| `ad_reward_earned` | `reward_type` | Ad revenue |
| `seat_claimed` | `org_id` (hashed) | Business adoption |
| `reminder_opened` | `hour` | Reminder value |
| `streak_updated` | `current` | Habit formation |

**Privacy:**

- Collect the minimum: phone number only if the user upgrades from an anonymous account. Name only for certificates. No contacts, no location (country is self-selected), no advertising ID before consent.
- Voice recordings are processed in memory and deleted after scoring. Opting in to "help improve" stores clips for 12 months in a separate bucket, with consent recorded.
- The privacy policy is written in plain language in all 4 UI languages and states clearly what an employer can and can't see.
- Comply with Google Play's Data safety form, Oman's Personal Data Protection Law, Saudi Arabia's PDPL, and the UAE PDPL. Keep data in a region the lawyer approves (to confirm: Supabase region, possibly Bahrain/Middle East or Frankfurt).
- Account deletion follows F12.

**Security:**

- Row-level security on every table. Service-role keys only inside Edge Functions. No secrets in the app.
- Play Integrity API on `/billing/verify`, `/speech/check` and `/translate` to block scripted abuse. Rate limits per user and per IP.
- Single-use seat codes with an 8-character Crockford base32 alphabet. Lock out after 5 wrong attempts per hour.
- Admin CMS and business dashboard: email magic link + mandatory 2FA for internal admins, and an audit log of content publishes and seat changes.

---

## 14. Content production pipeline and admin CMS

Content quality is the product, so every phrase passes two native checks before it ships. The admin CMS lives at `/admin` in the same Next.js app as the business dashboard and writes to the content tables in section 6.

**Pipeline for each phrase or lesson:**

1. **Write:** the Gulf Arabic content lead writes the dialogue scene, the Arabic text, the Latin pronunciation, gender forms and a usage note.
2. **Dialect review:** a second native speaker, ideally from a different GCC country, checks that it is natural and understood across the Gulf. Rejected items go back to step 1 with a comment.
3. **Translate:** one translator per language (Urdu, Hindi, Bangla) writes the meaning and the pronunciation spelling, using that script's transliteration table.
4. **Read-back check:** a second speaker of the learner language reads the pronunciation spelling aloud, unprompted, while the content lead listens. If the Arabic isn't understandable, the spelling is fixed.
5. **Record:** the CMS exports a recording script per voice. Files are named `{phrase_id}_{voice}_{speed}.wav` (48 kHz WAV masters).
6. **Process audio:** an automatic job trims silence, normalises loudness to −16 LUFS, encodes Opus at 32 kbps, uploads it, writes the `audio` row and its checksum, and flags clips over 6 seconds or with clipping.
7. **Assemble the lesson** in the lesson builder: drag in steps, choose phrases and distractors.
8. **Preview** on a device through a QR code that opens the lesson in the staging app.
9. **Publish:** status goes to published. A pack build job creates the track × language zip, bumps the version and pushes it to the CDN. Apps pick it up from `/content/catalog` on their next start.

**CMS features:**

- **Phrase editor:** Arabic, Latin, and every language side by side, with play buttons for each audio file and a status badge per language.
- **Workflow states:** draft → dialect review → translation → read-back → audio → published, with comments at each state.
- **Roles:** writer, dialect reviewer, translator (per language), audio editor, publisher, admin.
- **Bulk audio upload** matched by filename, with a report of missing or extra files.
- **Transliteration table editor** per script, with version history.
- **Review queue** for frequent Say it for me translations. One click promotes an item to a reviewed phrase in the phrasebook.
- **Pack publisher** with diff, version, size and rollback.
- **Audit log** of who changed and published what.

**v1 content workload:** 650 phrases × 3 languages = 1,950 translation entries, and 650 × 2 voices × 2 speeds = 2,600 audio clips. Budget about 4 recording days with retakes.

---

## 15. Delivery plan, testing and definition of done

One Flutter developer plus a part-time backend developer can ship v1 in five two-week sprints after the go/no-go gate. Content runs alongside the build, and a four-week closed beta in Oman comes before public launch.

**Chart — Five two-week sprints, then four weeks of beta before the May 3 launch** (build window after the go/no-go gate, 2027)

| Phase | Dates (2027) |
|---|---|
| Sprint 1 · Foundations | Jan 25 to Feb 7 |
| Sprint 2 · Lessons | Feb 8 to Feb 21 |
| Sprint 3 · Speech check | Feb 22 to Mar 7 |
| Sprint 4 · Say it, review | Mar 8 to Mar 21 |
| Sprint 5 · Money, business | Mar 22 to Apr 4 |
| Closed beta, Oman | Apr 5 to May 2 |
| **Public launch** | **May 3** |

*proposed build plan · 5 sprints, beta and launch, Jan to May 2027*

Each sprint ends with an internal build on test devices. Speech-score calibration (section 9) needs recordings collected during sprint 3.

**Sprint scope:**

1. **Foundations:** Flutter project, routing, ARB localisation and fonts, Supabase schema and row-level security, anonymous auth, CMS phrase editor, CI/CD (GitHub Actions to Play internal testing).
2. **Lessons:** catalog and pack download and import, SQLite mirror, lesson player, all 7 exercise types with offline fallbacks, onboarding (Flow A), Home and track map.
3. **Speech check:** recording UI, `/speech/check` with the Whisper service, normalisation and scoring, word feedback, daily limits, collection of the 300 calibration recordings.
4. **Say it, review:** `/translate` with cache, LLM and text-to-speech; `/stt`; phrasebook with search; My phrases; spaced-repetition review; streaks and reminders.
5. **Money and business:** Play Billing, `/billing/verify` and refund notifications, rewarded ads with server-side verification, paywall, seats and `/org/claim`, business dashboard, certificates and the verification page, analytics events, account deletion.
6. **Closed beta (Oman):** 200–500 workers recruited through employers and community groups, fortnightly releases, threshold tuning, store listing in 4 languages.

**Testing:**

- **Unit tests:** scoring and normalisation (with a fixed set of 200 labelled clips as a regression test), entitlement rules, spaced-repetition scheduling, sync replay.
- **Integration tests:** Edge Functions against a staging Supabase project, Play Billing test cards, AdMob test ads.
- **Device lab:** the reference 2 GB phone plus 3 popular Gulf worker phones (to confirm with beta data). Test offline mode, a killed app, low storage and slow 3G.
- **Usability tests:** 5 workers per language before beta. Each must finish onboarding and lesson 1 without help.
- **Content QA:** every published phrase has passed the read-back check (section 14), and audio plays in all 4 UI languages.
- **Store compliance:** Data safety form, account deletion, content rating, target API level.

**Definition of done for v1:**

- [ ] All F1–F12 acceptance criteria pass on the reference device
- [ ] Non-functional targets in section 12 are met
- [ ] 60 lessons and 650 phrases are published in Urdu, Hindi and Bangla, with both voices
- [ ] Speech-score green band reaches 90% or better precision on the calibration set
- [ ] Purchases, restores and refunds work end to end on the production Play account
- [ ] Business dashboard used by at least one pilot organisation in beta
- [ ] Crash-free sessions at 99.5% or better over the final 2 beta weeks
- [ ] Privacy policy and terms are published in 4 languages, and the Data safety form is approved
- [ ] Analytics dashboard shows day-1, day-7 and day-30 retention, conversion and speech success

---

## Conversion notes

These notes are about the PDF → Markdown conversion only; they are not part of the specification.

- **Section numbers** (1–15) were added to the top-level headings. The PDF headings are unnumbered, but its text refers to sections by number.
- **Diagrams** (app structure in section 3, system architecture in section 7) and the **delivery chart** (section 15) are redrawn as text/tables carrying the same labels. In the app-structure diagram, the arrows from Home and Learn go to the Lesson player ("open lesson"), and the arrows from Say it ("limit reached") and Profile ("Upgrade") go to the Paywall.
- **SQL** is reflowed so each statement sits on its own line group (the PDF wraps at page width, including mid-identifier in `'build_phrase'`). Content is unchanged.
- **Score formula** appears in the PDF as raw LaTeX source (`\text{score} = 100 \times \left(0.6\,(1 - \min(\mathrm{CER}, 1)) + 0.4\,W\right)`); it is written here in plain notation.
- **Right-to-left fragments in section 9, speech scoring step 3.** The PDF renders these inline in mixed-direction text, so the left/right order within each pair is ambiguous on the page. Best reading, taken from the PDF's text layer:
  - `ى→ي` (alef maqsura → ya) and `ة→ه` (ta marbuta → ha);
  - dialect equivalence examples `چ/ك` and `ي/ج`. In the rendered page the first letter of the first pair is small enough that it could be read as ج rather than چ; the text layer gives چ.
- **`/translate` example, `pronunciation` value** (`রাসি ইয়াওরনি`) is copied from the PDF's text layer as-is, including its Unicode composition of য়.
- The code-fenced JSON examples keep the PDF's `// request` / `// response` comments and the literal `"cache_reviewed | ai"` and `"https://cdn.../tts/ab12.opus"` placeholders.
