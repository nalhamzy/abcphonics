# Spec review — Yalla Khaleeji v1

Review of `SPEC.md` (Dec 8, 2026) before the build starts. Section numbers (§) refer to `SPEC.md`.

The spec is buildable as written: scope is explicit, the data model and API are concrete, and every feature has acceptance criteria. The items below are the places where it contradicts itself, leaves a decision open that the code needs, or carries a risk to the launch date or unit economics. They are ordered by how much they can hurt.

## 1. Decisions needed before sprint 2

| # | Issue | Why it matters | Suggested resolution |
|---|---|---|---|
| 1 | **Speech recording format vs minimum Android version.** §4 Flow C uploads 16 kHz mono Opus. Android's built-in Opus encoder only exists from Android 10 (API 29); the minimum is Android 8.0 (API 26, §12). | Android 8 and 9 phones cannot produce the specified upload with the `record` plugin. The "15 KB per check" data budget (§12) assumes Opus. | Accept AAC or AMR-WB from API 26–28 and Opus from 29+, and let the speech service decode both. Decide whether the 1 MB/day data budget holds for the fallback. |
| 2 | **Free offline packs vs "access is decided only on the server".** §8 lists `/content/pack` as public, §10 gives free users lesson 1 of each job track and offline packs for Survival only. | If the full job-track pack is public, paid lessons are one unzip away. If it is gated, free users cannot get their free lesson 1. | Publish a small free "sampler" pack per track (lesson 1) and gate the full pack behind an entitlement check. |
| 3 | **Pack size.** §12 caps a pack at 8 MB. Survival has 250 phrases × 2 voices × 2 speeds = 1,000 clips. At 32 kbps (4 KB/s) and roughly 2.5 s per normal clip and 3.3 s per slow clip, that is about 11–12 MB. | The Survival pack misses the release-blocking size target on audio alone. | Any of: ship one voice per phrase in the pack, drop separate slow recordings where time-stretch is good enough (F3 already allows it), or encode at 16–24 kbps. Also split audio (language-independent) from text (per language), so switching language does not re-download audio. |
| 4 | **Restore after reinstall on an anonymous account.** §10 says "Restore purchases works after reinstall". The week pass is a consumable, which Google Play does not return on restore, and an anonymous Supabase account is lost on reinstall (F12). | A learner who buys a pass or lifetime unlock without adding a phone number, then reinstalls or changes phone, loses progress; the pass cannot be restored at all, and the lifetime token is still bound to the old user id (`purchase_token` is unique). | Define `/billing/verify` to move a lifetime purchase to the new user id; state plainly that a week pass needs a saved account; prompt for the phone number at purchase time, not only after lesson 3. |
| 5 | **Daily limits are per account, and accounts are free.** Free limits (§10) are keyed on `user_id`; clearing app data creates a new anonymous user with fresh limits. | Unbounded AI cost from anyone who notices, with no purchase required. | Key the free limits on a Play Integrity device verdict or device hash as well as the user id. |
| 6 | **Unit economics of paid tiers.** Lifetime is $2.99 once (§10), with 100 translations and up to 300 speech checks a day, forever. The week pass is $0.49. | Before Play's fee, a heavy user can cost more in GPU, LLM and TTS than they ever paid. The lifetime tier is an open-ended liability. | Model cost per active paid user before fixing prices; consider lower fair-use caps or making lifetime cover lessons and packs while AI features keep a daily allowance. |
| 7 | **Phone OTP cost and abuse.** F12 uses SMS OTP. | SMS to Gulf and South Asian numbers is expensive relative to a $0.49 product, and OTP endpoints attract SMS-pumping fraud. Not in the cost controls (§9). | Budget it, rate-limit per device and per number prefix, and consider WhatsApp OTP. |
| 8 | **Speaker gender is not modelled.** `phrases.gender_form` and `/translate` cover the addressee only (§6, §8). | In Gulf Arabic the speaker's gender changes first-person forms (for example "I am tired"). Sunita and other women in the Domestic worker track would be taught masculine forms. | Add an optional speaker gender to the profile and a speaker form to phrases, or have the content lead confirm every first-person phrase is gender-neutral. |

## 2. Technical risks

- **Speech scoring accuracy (§9).** Whisper is biased toward Modern Standard Arabic and, with the target phrase as the initial prompt, toward "hearing" the expected words. Both push toward false greens for accented learners. The 300-clip calibration is the right control; treat it as a launch gate and budget time for a second tuning round. Expect green precision and recall to trade off sharply.
- **Speech latency (§12, p90 2.5 s).** A self-hosted GPU on Modal or RunPod has cold starts of many seconds. Meeting p90 needs at least one warm instance at all hours, which is a fixed monthly cost not mentioned in §9.
- **Edge Functions cannot decode audio.** Supabase Edge Functions cannot run ffmpeg or other native binaries. Decoding, the 0.4 s minimum-length check and voice detection (§9 step 1) therefore have to live in the speech service, not in `/speech/check`. The backend in this repo is built that way.
- **Speech-to-text for Urdu, Hindi and Bangla (§9).** Whisper's quality is noticeably lower in these languages than in English, and it confuses Urdu and Hindi script. The editable transcript field (§9) mitigates it; test with real workers early.
- **Azure voices reading dialect (§9).** `ar-SA-HamedNeural` and `ar-AE-FatimaNeural` are trained on standard Arabic. Dialect spellings and the Gulf چ and گ sounds may be mispronounced. Have the content lead audit a sample before relying on it for Say it for me.
- **AdMob server-side verification (§8, §10).** The SSV callback is a GET from Google's servers carrying a signature, with no user token. `/ads/reward` as specified (POST, user auth) cannot be the callback. Split it: a public signature-verified callback that writes the reward, and a user call that reads it.
- **Play Integrity (§13).** Phones without Google services (common Huawei models) and some grey-market devices fail integrity checks. Decide whether they are blocked or get reduced limits.
- **Data region (§13).** The spec suggests Bahrain or Frankfurt. Check that Supabase actually offers a Middle East region; if not, the choice is between Frankfurt and Mumbai, and Saudi PDPL transfer rules need the lawyer's sign-off either way.
- **Client clocks (§8 sync).** "Latest event wins" trusts the phone's clock, which is often wrong on cheap devices. Use server receive order as a tie-breaker and never trust client time for entitlements.

## 3. Gaps and contradictions

- **The first 60 seconds needs the network.** Goal 1 (§1) and Flow A step 5 expect green speech feedback on first open, but speech checks are online-only (§2) and the Survival pack downloads after onboarding (F11). The onboarding phrase and its audio must be bundled in the APK, and first open without a connection falls back to self-rating. Decide whether that still counts for the 60-second goal.
- **"Every instruction can be heard" (§2)** needs recorded prompts for every UI instruction in four languages. That audio is not in the content workload (§14) or the recording budget.
- **"Watch an ad for 1 free lesson" (Flow E)** has no table to record which lesson was unlocked or for how long. `usage_counters.ad_rewards` is one integer and cannot tell a speech-check reward from a translation reward or a lesson unlock.
- **Free speech checks run out inside two lessons.** A lesson has several `speak` steps and a 2–4 line `roleplay`; with a review session, 15 checks a day (§10) can be gone on day one. That may be the intended conversion pressure, but it works against the day-7 retention goal.
- **Certificates and offline learners (F10).** The certificate needs an average speech score of 70+. A learner who did the track offline has only self-rated steps and no score. Define whether they must redo speaking steps online.
- **Stacked week passes (§10).** Unspecified whether a second pass extends the first or overlaps it.
- **Entitlements after 24 hours offline (§10).** The app "caches `/me/entitlements` for 24 hours". Unspecified whether a paying user who stays offline longer is locked out. This repo keeps access until each entitlement's own end date.
- **Missing tables.** §6 has no tables for the sync event log (§8), seat-code lockout (§13), audit log (§13), deletion requests (F12), consent records (§13), transliteration tables, the Say it for me review queue, or CMS roles (§14). The first five are added in the migration and marked as beyond spec.
- **Leaving a company (§11).** "The organisation keeps the history up to that date" needs a snapshot; §6 has nowhere to store one.
- **Public certificate page (F10).** It shows a worker's name to anyone with the link. Certificate ids must be unguessable, and the worker should be told the page is public.
- **Schedule.** The DoD asks for day-30 retention on a 4-week beta, so day-30 numbers will exist only for the first days' cohort. Sprints 1–3 also overlap Ramadan 2027 (roughly Feb 8 to Mar 9), which affects recording sessions, native reviewers and usability tests with workers.
- **CI/CD.** The spec names GitHub Actions and Fastlane (§7); the studio's other apps release through Codemagic. Pick one.

## 4. Interpretations made in the code

These are choices the spec leaves open. Each is isolated and covered by tests, so changing one is a small edit.

| Area | Choice | Where |
|---|---|---|
| Streak freeze (F9) | One freeze is granted each time the streak reaches a multiple of 7; it covers exactly one missed day; at most 2 held. | `app/lib/domain/streak.dart` |
| Today's lesson (F2) | "Every third day" is counted in completed lessons. A free learner is offered an open lesson from the other track before a paywalled one. | `app/lib/domain/today.dart` |
| Review ladder (F8) | Fixed 1, 3, 7, 14, 30 days; `ease` is stored but unused. | `app/lib/domain/review.dart` |
| Step payloads (§6) | Payloads hold phrase ids only, so steps are language-independent; a culture tip shows a phrase's `note`. | `app/lib/domain/steps.dart` |
| Pack `content.json` (§6) | Shape defined and validated at import; a broken pack fails at import, not mid-lesson. | `app/lib/domain/pack.dart` |
| Rewarded ads (§10) | One ad adds both +15 checks and +5 translations; the 2-ads-a-day cap applies to both. | `supabase/functions/_shared/entitlements.ts` |
| Daily limit reset (§10) | Resets at midnight in `USAGE_DAY_TZ`, default `Asia/Dubai`. | same |
| Speech check billing (§9) | A check is consumed only after usable speech; silence, short clips and upstream failures are free. | `supabase/functions/speech-check/handler.ts` |
| Sync (§8) | Latest event wins for state, but a lesson's best score is the maximum and attempts are a count. | `supabase/functions/_shared/sync.ts` |
| Org progress (§11) | Counts all lessons in the batch's tracks, including ones finished before the seat was claimed. | `supabase/migrations/20261208000000_init.sql` |
