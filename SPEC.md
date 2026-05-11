# ABC Phonics: Letter Sounds — SPEC.md

> App Architect sign-off: 2026-05-11. Mobile-developer starts at §6 Task 1 and works top-to-bottom.
> UI/UX Designer starts at §5 and §7. Console-Operator starts at §14 Day 0 checklist.

---

## §1. Product

**One-line:** A tap-and-listen phonics app that teaches ages 3-6 every letter sound, example word, and tracing stroke — the earliest rung in the Ideal Intelligence K-3 literacy ladder.

**PMF metric:** 7-day retention >= 40% (parent re-opens for child's daily practice session); measured via SharedPreferences session counter (no analytics SDK — manual review via App Store / Play Console built-in retention charts).

**Source idea:** Studio brief — literacy funnel entry point below SpellBee (K-3) and Sight Words (K-3). Score: internal GO.

---

## §2. Identity

| Field | Value |
|---|---|
| Display name | ABC Phonics: Letter Sounds |
| Slug | abcphonics |
| Bundle ID | com.idealai.abcphonics |
| Firebase project | None — local-first, no Firebase |
| AdMob prefix | None — IAP-only, no ads |
| GitHub repo | idealintelligence/abcphonics (under mono-repo apps/abcphonics/) |
| Target platform | iOS + Android (phone + tablet portrait) |
| iOS minimum | 14.0 — required by flutter_tts 4.x and in_app_purchase 3.x; aligns with SpellBee/Sight Words baseline |
| Android minimum SDK | 23 (Android 6.0) — required by flutter_tts; covers 99%+ of active devices |

**Platform rationale:** Flutter cross-platform. No iOS-only APIs are needed. TTS and IAP are both well-supported on Flutter stable. Tablet support (iPad) is meaningful for this demographic — parents hand iPads to children, so landscape is permitted but portrait is primary layout.

---

## §3. Architecture Decisions

| Concern | Choice | Reason |
|---|---|---|
| Framework | Flutter 3.41.1 (stable), Dart 3.11.0 | Studio standard; matches SpellBee/Sight Words/Times Tables |
| State management | Riverpod 2.x (NotifierProvider + FutureProvider) | Studio standard; clean separation of mastery state and IAP state |
| Data layer | SharedPreferences (local-only) | No user account needed; offline-first; parental trust (no network calls); aligns with all other studio education apps |
| Auth | None | Ages 3-6; no account creation; no cloud sync required |
| Payments | in_app_purchase 3.x (direct Apple/Google) | No RevenueCat — subscription not needed; single one-time IAP is trivial to manage directly; avoids RevenueCat 30-day trial SDK friction for non-consumables |
| Storage | SharedPreferences only; all phonics data bundled as Dart const | Zero backend cost; zero latency; no privacy surface |
| TTS | flutter_tts 4.x | Cross-platform, no API key, works offline on device TTS engines |
| Network | None | Fully offline after install |
| Analytics | None (no SDK) | COPPA/COPPA-adjacent demographic; parental trust; built-in store metrics sufficient |
| CI/CD | Codemagic | Studio standard |
| Backend | None | Local-first; no Firebase project provisioned |

**Deviations from studio defaults:**
- No Firebase (no project): justified — local-first is correct for ages 3-6; parental trust; no network calls.
- No RevenueCat: justified — single non-consumable IAP; direct `in_app_purchase` is sufficient and removes SDK overhead.
- No analytics SDK: justified — COPPA-adjacent demographic; Apple/Google store charts provide retention; no behavioral tracking on children.

---

## §4. Firestore Schema

Not applicable. This app uses no Firebase and no Firestore. All state is stored in SharedPreferences on-device.

**SharedPreferences key schema:**

| Key | Type | Description |
|---|---|---|
| `ap_iap_full_unlock` | bool | True when user has purchased `com.idealai.abcphonics.full_unlock`. Written by IAP handler, read by entitlement provider. Default: false. |
| `ap_mastery_<letter>_correct` | int | Count of correct answers in MatchGame for this letter/digraph key. Letter keys: `a` through `z`, digraph keys: `ch`, `sh`, `th`, `wh`, `ph`, `ng`, `ck`, `qu`, `bl`, `br`. Default: 0. |
| `ap_mastery_<letter>_total` | int | Count of total attempts in MatchGame for this letter/digraph key. Default: 0. |
| `ap_tts_speed` | String | One of `slow`, `normal`, `fast`. Default: `normal`. |
| `ap_session_count` | int | Incremented on each cold launch; used for internal retention proxy. Default: 0. |

**Security note:** All writes are client-side only. No server, no rules file needed.

---

## §5. Screen Inventory

| # | Screen Name | Route / Type | Prototype Status | Notes for UI/UX Designer |
|---|---|---|---|---|
| 1 | HomeScreen | `/` — MaterialPageRoute root | Stub | Alphabet grid A-Z (26 cards) + Digraphs section below (10 cards). Free letters (A-M) colorful, tappable. Locked letters (N-Z + digraphs) show lock overlay. Large, chunky cards for small fingers. Colorful, one color per letter family. |
| 2 | LetterScreen | `/letter/:key` — push | Stub | Giant letter display (uppercase + lowercase, 120sp). Three example word chips (emoji + word text). "Hear Sound" primary button. "Trace It" secondary button. Mastery stars (0-3 based on correct/total ratio). |
| 3 | TraceScreen | `/trace/:key` — push | Stub | Full-screen canvas. Dashed guide letter path. Child traces with finger. Real-time CustomPainter stroke. "Good job!" celebration overlay on completion. Back to LetterScreen on dismiss. |
| 4 | MatchGameScreen | `/match` — push | Stub | Hear-a-sound game. Audio plays automatically on entry. 4 letter cards displayed. Correct = celebration + haptic. Wrong = shake + try again. Cycles through letters the child has visited. Tracks per-letter accuracy. |
| 5 | PaywallSheet | bottom sheet — modal | Stub | Single IAP option: $1.99 one-time unlock. Feature list of what unlocks (N-Z + digraphs). Restore Purchases link. No subscription option. No timer/urgency mechanics. |
| 6 | SettingsScreen | `/settings` — push | Stub | TTS speed selector (Slow / Normal / Fast). Restore Purchases. App version. Cross-promo tiles for Sight Words, SpellBee (url_launcher to App Store). Privacy policy link. |

---

## §6. MVP Build Order

Tasks are in strict dependency order. Each task is <= 1 day. Total: 10 tasks (under 12 cap).

**Task 1 — Scaffold + data layer (Day 1 morning)**
Create Flutter project from scratch at `apps/abcphonics/`. Add all pubspec.yaml dependencies. Write `lib/data/phonics_data.dart` with all 36 `PhonicsEntry` const objects (26 letters + 10 digraphs). Write `lib/purchases/iap_constants.dart`. Write `lib/core/constants/tokens.dart`. Run `flutter analyze` — must be clean before proceeding.

**Task 2 — SharedPreferences providers (Day 1 afternoon)**
Write `lib/providers/mastery_provider.dart` — `MasteryNotifier` (NotifierProvider) wrapping SharedPreferences. Tracks correct/total per letter key. Expose `getMastery(String key)`, `recordAttempt(String key, bool correct)`. Write `lib/providers/settings_provider.dart` — TTS speed preference. Write `lib/providers/iap_provider.dart` — `FutureProvider` reading `ap_iap_full_unlock` from SharedPreferences; `IapNotifier` for purchase + restore flow.

**Task 3 — HomeScreen grid (Day 2 morning)**
Implement `HomeScreen` with `GridView` of letter cards. Each card: letter label, background color from token palette, lock overlay for gated letters. Tapping a free card navigates to LetterScreen. Tapping a locked card opens PaywallSheet. "Digraphs" section header + row below main grid. FAB or top-right button navigates to MatchGameScreen. Settings icon in AppBar.

**Task 4 — LetterScreen + TTS (Day 2 afternoon)**
Implement `LetterScreen(String letterKey)`. Display uppercase + lowercase letter at 120sp. Render 3 example word chips (emoji Text widget + word Text widget in a Row, wrapped in a Chip/Container). "Hear Sound" button calls `flutter_tts` with `soundHint` string (e.g., "/a/ as in apple"). "Trace It" button navigates to TraceScreen. Mastery indicator: compute stars from SharedPreferences data. TTS speed respects settings_provider.

**Task 5 — TraceScreen CustomPainter (Day 3 morning)**
Implement `TraceScreen(String letterKey)`. Use `CustomPainter` for: (a) dashed guide path of the letter outline at ~80% screen width, (b) real-time stroke rendering as child drags finger (`GestureDetector` onPanUpdate writing to a `List<Offset>`). Distance-check algorithm: sample the child's trace path, compare against guide path anchors, threshold at 30px average deviation for "close enough." On success: show `AnimatedContainer` "Good job!" overlay with HapticFeedback.lightImpact(). Back button dismisses to LetterScreen.

**Task 6 — MatchGameScreen (Day 3 afternoon)**
Implement `MatchGameScreen`. On entry: pick a random `PhonicsEntry` as the target. Play TTS of its `soundHint` automatically. Display 4 letter cards: 1 correct + 3 random distractors (deduplicated, from same accessibility tier — all free if user has no unlock, or any if unlocked). Correct tap: HapticFeedback.mediumImpact(), animated celebration (scale + opacity tween), call `masteryNotifier.recordAttempt(key, true)`, advance to next round after 1.5s. Wrong tap: shake animation on tapped card, call `masteryNotifier.recordAttempt(key, false)`, allow retry (same round). "Next" button also available to skip. Replay sound button in header.

**Task 7 — PaywallSheet + IAP purchase flow (Day 4 morning)**
Implement `PaywallSheet` as a `showModalBottomSheet`. Use `in_app_purchase` to query product details for `com.idealai.abcphonics.full_unlock`. Display price from store (fallback: "$1.99"). "Unlock All Letters — $1.99" primary CTA button. On purchase success: write `ap_iap_full_unlock = true` to SharedPreferences, pop sheet, HomeScreen rebuilds to show all letters unlocked. Restore Purchases button: calls `InAppPurchase.instance.restorePurchases()`, listens to purchase stream for restored non-consumable, writes to SharedPreferences on success. Show SnackBar for "No purchases found" or error states. Pending state: CircularProgressIndicator on CTA button.

**Task 8 — SettingsScreen + cross-promo (Day 4 afternoon)**
Implement `SettingsScreen`. TTS speed `SegmentedButton` (Slow / Normal / Fast) — writes to `settings_provider`, flutter_tts speed is applied globally via provider watch. Restore Purchases button (same logic as PaywallSheet, reusable function). App version via `package_info_plus`. Cross-promo tiles: "Try Sight Words" and "Try SpellBee" — tapping opens App Store URL via `url_launcher`. Privacy policy link (url_launcher). Version string in footer.

**Task 9 — Polish: animations, haptics, accessibility (Day 5 morning)**
Add entry animations to HomeScreen cards (staggered fade-in on first load). Add Semantics labels to all interactive elements (letter cards, game buttons, paywall CTA). Verify TTS calls include `await tts.awaitSpeakCompletion(true)` so sounds don't overlap. Add `SystemChrome.setPreferredOrientations` portrait lock in main.dart. Add session counter increment on app cold launch. Verify all locked-state UI paths lead to PaywallSheet.

**Task 10 — Codemagic CI, analyze clean, release prep (Day 5 afternoon)**
Write `codemagic.yaml` with iOS + Android workflows. `flutter analyze` must be clean (zero warnings). `flutter build appbundle --release` must succeed. `flutter build ipa --release` (with provisioning). Verify PaywallSheet opens from both HomeScreen lock tap and SettingsScreen restore. Verify restore flow works in sandbox. Fill `pubspec.yaml` version `1.0.0+1`. Write `android/app/build.gradle` with correct applicationId and minSdk 23. Write `ios/Runner/Info.plist` with `ITSAppUsesNonExemptEncryption: false`.

---

## §7. Monetization Spec

**Primary lever: One-time IAP (non-consumable). No ads. No subscription.**

Rationale: Ages 3-6 parents expect a simple one-time unlock, not a recurring charge. Single price point removes friction. Consistent with SpellBee and Sight Words patterns. $1.99 is the lowest meaningful price tier, right for an educational app that parents sample first.

### Product Table

| Product ID | Type | Price | Entitlement | Store |
|---|---|---|---|---|
| `com.idealai.abcphonics.full_unlock` | Non-consumable | $1.99 | `full_unlock` (SharedPreferences bool) | Apple App Store + Google Play |

### Free vs. Paid Content

| Feature | Free (A-M) | Paid (full_unlock) |
|---|---|---|
| Letter cards A-M | Yes | Yes |
| Letter cards N-Z | No (locked) | Yes |
| All 10 digraphs (ch, sh, th, wh, ph, ng, ck, qu, bl, br) | No (locked) | Yes |
| TTS sounds for A-M | Yes | Yes |
| TTS sounds for N-Z + digraphs | No | Yes |
| Tracing for A-M | Yes | Yes |
| Tracing for N-Z + digraphs | No | Yes |
| MatchGame (free letters only) | Yes | Yes (all letters) |

### Paywall Trigger Points

| Trigger | Where | Behavior |
|---|---|---|
| Tap locked letter card (N-Z or digraph) on HomeScreen | HomeScreen | Open PaywallSheet |
| Tap "Trace It" on LetterScreen for a locked letter | LetterScreen (edge case — shouldn't normally be reachable but guard it) | Open PaywallSheet |
| Tap "Restore Purchases" in SettingsScreen | SettingsScreen | Initiate restore flow inline (no sheet) |

### Trial Mechanics

None. One-time purchase, no trial period. Apple does not support trials on non-consumables. Do not add a "try premium for 3 days" mechanic — it adds complexity for no benefit at this price point.

### Restore Purchases

Required by Apple App Store Review Guidelines 3.1.1. Must be accessible from both PaywallSheet and SettingsScreen. On restore success: `ap_iap_full_unlock = true` written to SharedPreferences. HomeScreen rebuilds automatically via provider watch.

---

## §8. Notification Spec

No push notifications (FCM not integrated — no Firebase). No local notifications in v1.

Rationale: Ages 3-6 demographic. Notifications to a child's device are a parental trust concern. The app is used in supervised sessions. Adding reminders ("Time to practice!") is a post-v1 feature explicitly excluded (see §10).

No notification channels, no APNs key setup needed for v1.

---

## §9. Analytics Events

No analytics SDK in v1. Rationale: COPPA-adjacent demographic; no behavioral tracking on children; parental trust; Apple/Google store built-in retention charts are sufficient for v1 go/no-go decisions.

**Manual proxy metrics tracked via SharedPreferences:**

| Key | What it measures |
|---|---|
| `ap_session_count` | Cold launch count — proxy for 7-day retention when cross-referenced with store data |
| `ap_mastery_<letter>_correct` + `_total` | Per-letter engagement depth — visible in SettingsScreen if a "Progress" section is added post-v1 |

Post-v1 analytics addition (if retention data from store suggests need): add Firebase Analytics with `firebase_analytics` only after confirming the app is not placed in the Kids Category — standard consent flow applies for 4+ rating.

---

## §10. Non-MVP Scope

The following features are explicitly NOT in v1. Mobile-developer must not implement any of these:

1. **Daily reminder notifications** — "Practice time!" push or local notification. Parental trust concern. Post-v1 with opt-in consent.
2. **Progress/report screen** — Summary of mastery across all letters, percentage correct, streak counter. Data exists in SharedPreferences but no UI in v1.
3. **Multiple child profiles** — Separate mastery state per child on one device. Single-profile only in v1.
4. **Audio recording / microphone** — Child speaks the letter sound, app gives feedback. No microphone permission in v1.
5. **Letter animations / writing video** — Animated stroke-order videos showing how to write each letter. TraceScreen uses static guide path only in v1.
6. **Sight Words or SpellBee deep integration** — Cross-app progress linking. Cross-promo tiles are links only (url_launcher to App Store).
7. **iCloud / Google backup of mastery data** — SharedPreferences only, device-local. No sync in v1.
8. **Landscape layout** — Portrait primary only. Tablet is acceptable in portrait. No custom landscape layout in v1.
9. **Parental gate** — Math challenge before accessing settings/IAP. Parental awareness sheet is shown implicitly via standard store UI. Not implemented in v1.
10. **Alternative TTS voices** — Uses system default TTS voice only. No voice selection in v1.
11. **Word-level games** — Matching a sound to a picture, or spelling CVC words. MatchGame is letter-only in v1.

---

## §11. Third-Party SDKs

| SDK | Package | Purpose | License | Cost | iOS Min | Notes |
|---|---|---|---|---|---|---|
| Riverpod | flutter_riverpod ^2.6.1 | State management | MIT | Free | 12.0+ (Flutter requirement) | Studio standard. No code-gen in v1 (no riverpod_generator) — keeps build simple. |
| SharedPreferences | shared_preferences ^2.3.3 | Local key-value storage | BSD-3 | Free | 12.0+ | Studio standard for local-first apps. |
| In-App Purchase | in_app_purchase ^3.2.0 | One-time IAP | BSD | Free | 14.0 | Drives iOS 14.0 minimum. Direct (no RevenueCat). |
| Flutter TTS | flutter_tts ^4.2.0 | Text-to-speech for letter sounds | BSD | Free | 14.0 | Uses AVSpeechSynthesizer on iOS. Works offline. Drives iOS 14.0 minimum. |
| Equatable | equatable ^2.0.5 | Value equality for PhonicsEntry | MIT | Free | Any | Used for data model equality. |
| Package Info Plus | package_info_plus ^8.1.0 | App version in SettingsScreen | BSD | Free | 12.0+ | Studio standard. |
| URL Launcher | url_launcher ^6.3.1 | Cross-promo App Store links | BSD | Free | 12.0+ | Studio standard. |

**Packages NOT included vs. Stride:**
- `firebase_*` — no Firebase in this app.
- `purchases_flutter` (RevenueCat) — single non-consumable IAP; direct `in_app_purchase` is simpler.
- `geolocator` — no GPS needed.
- `flutter_local_notifications` — no notifications in v1.
- `share_plus` — no sharing mechanic in v1.

**pubspec.yaml SDK constraint:** `sdk: ^3.11.0` (matches studio Flutter 3.41.1 / Dart 3.11.0).

---

## §12. Risks and Mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| TTS engine not available or silent on device | Medium | High — core feature | flutter_tts gracefully returns error; show visual "sound unavailable" indicator rather than crash. Add `await tts.isLanguageAvailable('en-US')` check on init. |
| in_app_purchase product not found (sandbox misconfiguration) | Medium | High — paywall broken | On `null` product details, show "$1.99" hardcoded price string and still allow purchase attempt; log to console in debug. Write integration test checklist item in §13. |
| Apple Kids Category restriction | Low | High — would prohibit IAP | App is NOT submitted to Kids Category. Age rating: 4+. Same approach as Times Tables. Add explicit note to ASO specialist: do NOT select Kids Category in App Store Connect. |
| COPPA compliance concern | Low | High — regulatory | No data collection, no network calls, no analytics SDK. PrivacyInfo.xcprivacy declares UserDefaults only. Privacy Policy URL (static page) linked in SettingsScreen. |
| CustomPainter trace performance on older devices | Low | Medium — janky trace | Limit `List<Offset>` to last 500 points using a circular buffer; `shouldRepaint` returns true only when point count changes. Test on iPhone SE (375pt) specifically. |
| Dart const PhonicsEntry compile errors | Low | Medium — blocks Task 1 | All 36 entries are written as `const` before any screen work begins. `flutter analyze` required clean at end of Task 1. |
| Google Play Billing Library compatibility | Low | Low | `in_app_purchase 3.x` targets Play Billing Library 6.x; `minSdk 23` is compatible. No special flag needed. |
| Emoji rendering inconsistency across OS versions | Low | Low | Emoji are display-only (Text widget). Flutter renders from system emoji font. Tested visually on iOS 14 and Android 6. No mitigation needed beyond visual QA. |

---

## §13. Definition of Done for v1

QA-tester runs this checklist line by line before sign-off. All items must be checked.

### Code quality
- [ ] `flutter analyze` returns zero warnings, zero errors, zero infos (or only accepted ignores documented in analysis_options.yaml).
- [ ] `flutter build appbundle --release` succeeds with no errors.
- [ ] `flutter build ipa --release` succeeds with provisioning profile (or `--no-codesign` locally; full codesign passes in Codemagic).
- [ ] No `print()` statements in production code (use `debugPrint()` guarded by `kDebugMode` if needed).

### Data layer
- [ ] All 36 PhonicsEntry objects compile as `const` — A through Z (26) + ch, sh, th, wh, ph, ng, ck, qu, bl, br (10).
- [ ] SharedPreferences reads/writes verified: mastery increments correctly in MatchGame, persists across hot-restart.
- [ ] `ap_iap_full_unlock = true` in SharedPreferences unlocks N-Z and all digraphs on HomeScreen without restart.

### HomeScreen
- [ ] Letters A-M: tappable, navigate to LetterScreen.
- [ ] Letters N-Z + digraphs: show lock overlay, tap opens PaywallSheet.
- [ ] Digraphs section visible below main alphabet grid.
- [ ] Tested on iPhone SE 375pt (no overflow, cards legible).
- [ ] Tested on iPhone Pro Max 430pt (cards scale appropriately).
- [ ] Tested on iPad (portrait — grid reflows to wider column count without breaking).

### LetterScreen
- [ ] Uppercase and lowercase letter displayed at large size (>= 100sp).
- [ ] All 3 example words with emoji visible without scrolling on iPhone SE.
- [ ] "Hear Sound" button plays TTS with the correct soundHint string.
- [ ] TTS respects speed setting from SettingsScreen (slow/normal/fast).
- [ ] "Trace It" button navigates to TraceScreen.
- [ ] Mastery indicator shows 0, 1, 2, or 3 stars based on correct/total from SharedPreferences.

### TraceScreen
- [ ] Dashed guide letter visible on canvas.
- [ ] Finger drag draws real-time stroke.
- [ ] "Good job!" overlay appears after a reasonable trace (manual QA — no automated assert needed).
- [ ] Back button returns to LetterScreen without crashing.
- [ ] No ANR / jank on iPhone SE during continuous pan gesture.

### MatchGameScreen
- [ ] TTS plays automatically on screen entry.
- [ ] 4 letter cards displayed; exactly 1 is correct.
- [ ] Correct tap: haptic, celebration animation, mastery recorded.
- [ ] Wrong tap: shake animation, mastery total incremented, retry allowed.
- [ ] Replay sound button replays TTS.
- [ ] Game cycles to next letter after correct answer (1.5s delay).

### PaywallSheet
- [ ] Opens from: locked HomeScreen card tap.
- [ ] Product price loaded from store (or hardcoded fallback "$1.99" if unavailable).
- [ ] "Unlock All Letters" CTA initiates purchase flow.
- [ ] Purchase success: `ap_iap_full_unlock` written, sheet dismissed, HomeScreen shows all unlocked.
- [ ] "Restore Purchases" button: in sandbox, restores previously purchased non-consumable.
- [ ] "Restore Purchases" with no prior purchase: shows SnackBar "No previous purchase found."
- [ ] Loading states: CTA shows CircularProgressIndicator during purchase/restore.

### SettingsScreen
- [ ] TTS speed selector: changing speed affects next TTS playback.
- [ ] Restore Purchases: same behavior as PaywallSheet restore.
- [ ] App version string displays correctly.
- [ ] Cross-promo tile "Try Sight Words" opens App Store URL via url_launcher.
- [ ] Cross-promo tile "Try SpellBee" opens App Store URL via url_launcher.

### Device matrix
- [ ] iPhone SE (1st/2nd gen) — 375pt — no overflow on any screen.
- [ ] iPhone 16 Pro Max — 430pt — no excessive whitespace, layout looks intentional.
- [ ] iPad (any) — portrait — HomeScreen grid reflows cleanly.
- [ ] Android phone (Pixel 6 or equivalent, API 33) — all screens function.
- [ ] Android tablet (optional but noted) — portrait acceptable.

### iOS Info.plist
- [ ] `ITSAppUsesNonExemptEncryption` = false.
- [ ] `PrivacyInfo.xcprivacy` present, declares NSPrivacyAccessedAPITypeReasons for NSUserDefaultsUsage only.
- [ ] No `NSMicrophoneUsageDescription` (no mic in v1).
- [ ] No `NSLocationWhenInUseUsageDescription` (no GPS).

### Android
- [ ] `android/app/src/main/AndroidManifest.xml` includes `com.android.vending.BILLING` permission.
- [ ] minSdkVersion = 23 in build.gradle.
- [ ] No `ACCESS_FINE_LOCATION` or `RECORD_AUDIO` permissions declared.

---

## §14. Build and Release Plan

### Milestone table

| Milestone | Target Date | Owner | Notes |
|---|---|---|---|
| Day 0: Register bundle ID at Apple Developer | 2026-05-11 | console-operator | `com.idealai.abcphonics` — must register >= 24h before first iOS build. Create App ID, enable In-App Purchase capability. |
| Day 0: Create app in App Store Connect | 2026-05-11 | console-operator | App name: "ABC Phonics: Letter Sounds". Primary language: English. Age rating: 4+. Category: Education. NOT Kids Category. |
| Day 0: Create app in Google Play Console | 2026-05-11 | console-operator | Package: com.idealai.abcphonics. Rated for Everyone (ages 3+). Education category. |
| Day 0: Create IAP product in both stores | 2026-05-11 | console-operator | Product ID: `com.idealai.abcphonics.full_unlock`. Non-consumable. Price: $1.99 (Tier 1). Must be in "Ready to Submit" state before sandbox testing. |
| Day 0: Generate upload keystore, commit to repo | 2026-05-11 | console-operator | `keytool -genkey -v -keystore abcphonics-upload.jks`. Commit encrypted keystore. Register debug + upload SHA-1 + SHA-256 (even without Firebase — needed for Play app signing). |
| Day 0: Push repo to GitHub, init Codemagic | 2026-05-11 | ci-cd-engineer | Repo must exist before Codemagic can be connected. Add `codemagic.yaml`. |
| Day 1: Task 1 + 2 complete | 2026-05-12 | mobile-developer | Scaffold, data layer, providers. `flutter analyze` clean. |
| Day 2: Task 3 + 4 complete | 2026-05-13 | mobile-developer | HomeScreen + LetterScreen + TTS working. |
| Day 3: Task 5 + 6 complete | 2026-05-14 | mobile-developer | TraceScreen + MatchGameScreen working. |
| Day 4: Task 7 + 8 complete | 2026-05-15 | mobile-developer | PaywallSheet + IAP + SettingsScreen. |
| Day 5: Task 9 + 10 complete | 2026-05-16 | mobile-developer | Polish + CI green + release build. |
| v1.0.0 IPA + AAB manual upload | 2026-05-17 | console-operator | First build must be uploaded manually (Apple/Google policy). Codemagic generates artifacts; console-operator submits. |
| v1.0.0 TestFlight internal review | 2026-05-18 | qa-tester | Run §13 checklist. |
| v1.0.0 Google Play internal test | 2026-05-18 | qa-tester | Run §13 checklist on Android. |
| v1.0.1 – v1.0.4 bug-fix releases | 2026-05-19 to 2026-05-22 | mobile-developer | Manual upload each time (Apple/Google bootstrap window). |
| v1.0.5+ auto-publish | 2026-05-23+ | ci-cd-engineer | Codemagic auto-publish kicks in. Standard pattern per ops/ci-cd/playbooks/release-runbook.md. |
| App Store submission | 2026-05-24 | console-operator | Submit for App Store Review. Expected review: 24-48h. |
| Google Play production rollout | 2026-05-24 | console-operator | 20% staged rollout, then 100% after 48h. |

### v1.0.x Bootstrap Pattern

Versions 1.0.0 through 1.0.4: built by Codemagic, artifacts downloaded, uploaded manually to App Store Connect and Google Play Console by console-operator. This is required by both platforms for brand-new apps.

Version 1.0.5 and later: Codemagic `publishing` block activates auto-submit to TestFlight and Google Play internal track.

### APNs Key Note

Not needed for v1 — no push notifications. Do not provision an APNs key. If notifications are added post-v1, provision then.

---

## §15. Stack Summary

| Concern | Choice | Reason |
|---|---|---|
| Framework | Flutter 3.41.1 / Dart 3.11.0 | Studio standard; cross-platform; stable |
| State | Riverpod 2.x — NotifierProvider + FutureProvider | Clean IAP + mastery separation; studio standard |
| Storage | SharedPreferences | Local-first; no network; parental trust; COPPA-safe |
| Auth | None | Ages 3-6; no account needed |
| Backend | None | Fully offline; all data bundled or device-local |
| Payments | in_app_purchase 3.x (direct) | Single non-consumable; no RevenueCat overhead |
| TTS | flutter_tts 4.x | Offline; no API key; AVSpeechSynthesizer on iOS |
| Analytics | None | COPPA-adjacent; store metrics sufficient; parental trust |
| Ads | None | IAP-only; same demographic as SpellBee/Sight Words |
| CI/CD | Codemagic | Studio standard |
| iOS min | 14.0 | Driven by in_app_purchase 3.x + flutter_tts 4.x |
| Android min | SDK 23 | Driven by flutter_tts; covers 99%+ active devices |

---

## §A. What This App Refuses to Do

**Refusal 1: No subscription pricing.**

The category leader (Khan Academy Kids, ABCmouse) charges $8-10/month subscriptions for ages 2-8. ABC Phonics refuses subscriptions entirely — one payment, forever, for parents of a 3-year-old.

- What does the user GAIN from the absence? Zero billing anxiety. Parents hand the iPad to a toddler without worrying about a charge renewing while they forgot. Trust is the product.
- Which competitor is most threatened? ABCmouse ($13/month). Their subscription model is built on inertia (parents forget to cancel). They cannot credibly drop to a one-time model without destroying $180M+ ARR.
- Positioning line: "One tap. One dollar ninety-nine. No subscription ever."

**Refusal 2: No account creation / no login.**

ABCmouse, Khan Academy Kids, Endless Alphabet all require an account (email, password, sometimes credit card up front). ABC Phonics opens to the alphabet grid immediately — zero friction.

- What does the user GAIN? A 3-year-old can use the app before the parent finishes reading the App Store description. Speed of first value is the trust signal.
- Which competitor is most threatened? Endless Alphabet (Originator) — their account model also enables cross-device sync (which they charge for). They cannot remove accounts without breaking their sync feature.
- Positioning line: "No account. No password. Just the alphabet."

**Refusal 3: No video content / no animated characters.**

ABCmouse and Khan Academy Kids are video-heavy. Production costs are high; file sizes balloon; parents worry about screen time quality. ABC Phonics is interactive-only — the child is always doing something, not watching something.

- What does the user GAIN? No passive screen time. App is 100% interactive (tap, hear, trace, match). Smaller download size. No streaming dependency.
- Which competitor is most threatened? ABCmouse — their video library is their differentiation and their cost center. They cannot remove video without losing their primary marketing hook.
- Positioning line: "No videos. No characters. Just your child learning."

**Refusal 4: No gamification streaks / points / leaderboards.**

Duolingo for Kids and many phonics apps use streaks, coins, and reward systems that create anxiety ("I broke my streak!") and distract from learning. ABC Phonics shows mastery stars per letter — that's the only feedback. No streak counter, no global leaderboard, no reward chest.

- What does the user GAIN? Children learn at their pace without artificial urgency. Parents don't deal with meltdowns over broken streaks. The app can be put down and picked up without penalty.
- Which competitor is most threatened? Duolingo ABC — their entire engagement loop is streak-based. Removing it would require rebuilding their retention model.
- Positioning line: "No streaks to break. No pressure. Learn whenever."

**Refusal 5: No ads — ever, including after the IAP purchase.**

Many free kids apps show ads until you pay, and some show ads even in the "premium" tier (banner ads in content areas). ABC Phonics has no ad SDK, no ad network account, no ad placeholder in any layout. The free tier (A-M) is genuinely ad-free.

- What does the user GAIN? Parents can hand a device to a 3-year-old without a toddler accidentally tapping a car insurance ad. Category trust signal.
- Which competitor is most threatened? Many mid-tier phonics apps (Starfall, etc.) that use ads to monetize the free tier. Their ad revenue dependency prevents removing ads without a revenue model replacement.
- Positioning line: "No ads — not even on the free letters."

---

## §B. The Share Moment

**Persona:** 31-year-old mom in Austin, 8:12pm on a Thursday. Her 4-year-old just traced the letter B and the app said "Good job!" She's sitting next to her daughter on the couch.

**The literal text message (to her friend Mia, also a mom):**

> "ok lol jess just traced a B and got SO excited. this app is actually good. abc phonics: letter sounds. it's like $2 for the full thing and it has the sounds and tracing. no ads, no subscription, no account. just download it for lily"

**Analysis:**

- Does the message have a hook in the first 7 words? Yes — "jess just traced a B and got SO excited." The child's reaction is the hook. Friend's brain immediately pictures her own child doing this.
- Does it require explanation? No. "Sounds and tracing" is self-explanatory. "$2 for the full thing" removes every barrier instantly. "No ads, no subscription, no account" removes every parental objection in one line.
- What is it sent with? A screen recording of the daughter tracing the B and the "Good job!" overlay appearing. This is the share artifact. The TraceScreen "Good job!" moment IS the share mechanic — it's visually delightful, short (5 seconds), and captures a real child milestone.
- Would the recipient open the App Store from that message? Yes — because the sender says "download it for lily" (directive, not a suggestion). The social proof is the sender's own child's reaction, not a review. And $2 is below the "think about it" threshold.

**SPEC implication:** The "Good job!" celebration overlay on TraceScreen (Task 5) must be screen-recording worthy — large, colorful, a moment of genuine delight. This is load-bearing for organic distribution. It must NOT be a generic green checkmark. ui-ux-designer: design this overlay as the single most visually memorable moment in the app. It is the share artifact. See §6 Task 9 polish pass.
