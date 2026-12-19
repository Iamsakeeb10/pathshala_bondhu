# Google Play Store readiness checklist — BRICKBOX HRM

**App:** BRICKBOX HRM (`com.hrm.brickbox`)  
**Audit date:** 18 November 2026  
**Scope:** Full Flutter/Android codebase + current Google Play Developer Program Policies / Play Console requirements  
**Verdict:** **In-app blockers addressed (19 Nov 2026).** Remaining work is primarily website publish + Play Console declarations (Data safety, demo login, Advertising ID) and a signed AAB.

Sources used (official):

- [Play Console requirements](https://support.google.com/googleplay/android-developer/answer/10788890)
- [User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311)
- [Data safety form](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111)
- [Prepare app for review (App content)](https://support.google.com/googleplay/android-developer/answer/9859455)
- [Location / sensitive permissions](https://support.google.com/googleplay/android-developer/answer/16558241)
- [Photo & Video permissions](https://support.google.com/googleplay/android-developer/answer/14115180)
- [Prominent disclosure best practices](https://support.google.com/googleplay/android-developer/answer/11150561)
- [Target API level](https://developer.android.com/google/play/requirements/target-sdk)
- [16 KB page sizes](https://developer.android.com/guide/practices/page-sizes)
- [Advertising ID](https://support.google.com/googleplay/android-developer/answer/6048248)

---

## How to use this doc

| Status | Meaning |
|--------|---------|
| **BLOCKER** | Will fail review, reject the release, or create a clear policy violation if ignored |
| **TODO** | Required or strongly expected before production publish |
| **VERIFY** | Confirm on a release AAB / Play Console before shipping |
| **OK** | Already aligned with current evidence |

Checkboxes are for your team. Do not upload a production track until every **BLOCKER** is done.

---

## 1. BLOCKERS (must fix before upload)

### 1.1 Privacy policy is inaccurate vs this app — **DONE (copy) / VERIFY (live site)**

**Canonical URLs (use these everywhere):**

- Privacy: [https://brickbox.xyz/privacy-and-policy/](https://brickbox.xyz/privacy-and-policy/)
- Account deletion section: [https://brickbox.xyz/privacy-and-policy/#account-deletion](https://brickbox.xyz/privacy-and-policy/#account-deletion)

Repo copy ready to publish: [`docs/website/EXISTING_PRIVACY_POLICY.md`](website/EXISTING_PRIVACY_POLICY.md) (foreground Mobile Punch only; Firebase / Maps / geocoders disclosed; Account Deletion section with `#account-deletion`).

**Remaining (website / Console — not Flutter code):**

- [ ] Publish the updated copy to `https://brickbox.xyz/privacy-and-policy/`
- [ ] Set heading HTML id `account-deletion` so the `#` anchor works
- [ ] Paste privacy URL in Play Console → App content → Privacy policy

### 1.2 No in-app privacy policy link — **FIXED**

Help & Support now includes a **Privacy Policy** row opening `AppConstants.privacyPolicyUrl`.

- [x] In-app privacy link
- [ ] Paste the same URL in Play Console → App content → Privacy policy

### 1.3 Account deletion (in-app + web) — **FIXED (app) / VERIFY (site)**

Product decision: **no native self-serve delete**; in-app path opens the public Account Deletion section (request via Contact Us / email).

- [x] In-app **Request Account Deletion** row on Help & Support → `AppConstants.accountDeletionUrl`
- [ ] Confirm live page includes Account Deletion + working `#account-deletion` anchor
- [ ] Play Console Data safety → Data deletion URL = `https://brickbox.xyz/privacy-and-policy/#account-deletion`
- [ ] Ops/backend: process deletion requests (not freeze-only) per policy retention rules

### 1.4 Data safety form — **BLOCKER (Console only)**

Inventory for the form (still required before upload):

| Data / SDK | Collected / shared? | Notes for the form |
|------------|---------------------|--------------------|
| Account credentials (email/password) | Yes | Auth to `https://hrms.brickbox.xyz/api` over HTTPS |
| Name, phone, avatar, org HR fields | Yes | Profiles, directory, create/edit employee |
| Approximate / precise location | Yes | Mobile punch + map preview (foreground) |
| Photos / files | Yes | Avatar (`image_picker`), leave attachments (`file_picker`) |
| Device / diagnostics | Yes | Crashlytics |
| App activity / analytics | Yes | Firebase Analytics (release only) |
| Advertising ID | Yes (merged) | Via Firebase Analytics |
| Tokens | Stored on device | `SharedPreferences` |

**Fix (Play Console):**

- [ ] Complete Data safety after live privacy page matches §1.1
- [ ] Declare Firebase Analytics + Crashlytics sharing with Google
- [ ] Declare location collected / shared with employer + geocoding / Maps as applicable
- [ ] Encryption in transit: **Yes**
- [ ] Data deletion URL: `https://brickbox.xyz/privacy-and-policy/#account-deletion`

### 1.5 Hardcoded third-party API keys in source — **FIXED (code) / VERIFY (ops)**

- [x] Removed LocationIQ / Geoapify plaintext defaults from `location_config.dart`
- [x] Geocoding skips unconfigured providers (falls back to Nominatim)
- [ ] **Rotate** previously committed LocationIQ / Geoapify keys (treat as compromised)
- [ ] Pass keys via `--dart-define=LOCATIONIQ_API_KEY=…` / `GEOAPIFY_API_KEY=…` in release CI
- [ ] Restrict Google Maps key in Cloud Console (`com.hrm.brickbox` + upload + Play App Signing SHA-1)

### 1.6 Reviewer demo credentials — **BLOCKER (Console only)**

**Fix (Play Console → App content → Sign-in details):**

- [ ] Provide a **working demo account** (admin + staff if features differ)
- [ ] Keep account active for review; enable Mobile Punch / leave / directory as needed
- [ ] Document any OTP / tenant / device gates in “Any other instructions”

### 1.7 Location permission UX — **FIXED**

- [x] Punch screen **does not** auto-request system location on open
- [x] **Accept / Not now** disclosure (`AppConfirmDialog`) before `Geolocator.requestPermission()`
- [x] Location used only for Mobile Punch verification

### 1.8 Advertising ID declaration — **BLOCKER (Console only)**

Merged manifest still includes `AD_ID` via Firebase Analytics (by design).

- [ ] Play Console → App content → **Advertising ID** → **Yes**, purpose **Analytics**

---


## 2. Play Console / policy TODOs (required declarations)

Complete on **App content** before production:

- [ ] **Privacy policy** URL (§1.1–1.2)
- [ ] **Data safety** + **Data deletion** (§1.3–1.4)
- [ ] **Ads** declaration → **No** (no ad SDKs found; Analytics ≠ ads label, but Ad ID form is separate)
- [ ] **Target audience** → 18+ / not directed to children (HRM workforce app). Do **not** select children.
- [ ] **Content ratings** questionnaire (IARC) — unrated apps can be removed
- [ ] **Government apps** declaration (likely **No** unless published for a government entity)
- [ ] **Health apps** declaration — select **no health features** unless you claim Health Connect (you do not)
- [ ] **News / financial / other** forms as shown under Needs attention
- [ ] **Package name registration / developer verification** for `com.hrm.brickbox` ([Play Console requirements §3.4](https://support.google.com/googleplay/android-developer/answer/10788890))
- [ ] **Store listing**: short & full description, graphic assets, contact email, category (Business / Productivity)

### Store listing assets — **TODO**

| Asset | Requirement | Repo status |
|-------|-------------|-------------|
| App icon | 512×512 | Source `assets/images/rec_1024_centered.png` + generated launcher icons — **VERIFY** final Play icon |
| Feature graphic | 1024×500 | **Missing** in repo |
| Phone screenshots | ≥2 | **Missing** (capture from release build) |
| 7" / 10" tablet (optional) | If you claim tablet support | Portrait-locked phone UI — declare phone-first |
| Promo video | Optional | — |

- [ ] Create feature graphic and phone screenshots from a **release** build.
- [ ] Listing text must match real features (attendance, mobile punch GPS, leave, directory) — no background-tracking claims.

---

## 3. Technical / release TODOs

### 3.1 Already in good shape — **OK**

| Item | Evidence |
|------|----------|
| Application ID | `com.hrm.brickbox` |
| API transport | `https://hrms.brickbox.xyz/api` |
| `useFakeApi` | `false` in `AppConstants` |
| `forceShowMobilePunchForTesting` | `false` |
| Photo/Video broad storage | Explicitly **removed** in `AndroidManifest.xml` (`READ_MEDIA_*`, legacy storage) — aligns with Photo Picker policy |
| Camera for avatar | Via `image_picker` intents / Photo Picker path; no broad media permission in app manifest |
| Upload keystore | Local `upload-keystore.jks` + `key.properties` (gitignored under `android/.gitignore`) |
| Firebase Android | `android/app/google-services.json` present for `com.hrm.brickbox` |
| Analytics/Crashlytics collection | Release-only (`kReleaseMode`) |
| Target / compile SDK | Flutter toolchain defaults **API 36** (meets Aug 31, 2026 Play target rule for phone apps) |
| Min SDK | Flutter default **24** |

### 3.2 Build & signing — **TODO**

- [ ] Enroll **Play App Signing** (required for new apps).
- [ ] Upload an **AAB** (`flutter build appbundle --release`), not a raw debug APK.
- [ ] Pass **upload** key SHA-1/256 into Firebase + Maps key restrictions; after first upload, also add **App signing key** certificate from Play Console.
- [ ] Confirm release signing uses the upload keystore (not debug) when `key.properties` is present — `android/app/build.gradle.kts` already switches to release signing when the file exists.
- [ ] Keep `key.properties` / `*.jks` **out of git** (already ignored). Never share keystore passwords in tickets/docs.
- [ ] Bump `pubspec.yaml` `version:` (`1.0.0+1`) appropriately for each Play upload (`versionName+versionCode`).
- [ ] Keep `AppConstants.appVersion` in sync with the store version string.

### 3.3 16 KB page size — **VERIFY**

Play requires 16 KB page-size support for apps targeting Android 15+.

- [ ] Build release AAB with your current Flutter SDK.
- [ ] In Play Console → App bundle explorer, confirm **16 KB compatibility**.
- [ ] If native libs fail, upgrade Flutter / plugins (Maps, Firebase, geolocator) and rebuild.

### 3.4 Manifest hygiene — **TODO**

Merged manifest currently includes Geolocator’s `GeolocatorLocationService` (`foregroundServiceType="location"`) even though the app does **not** use background/stream location APIs in Dart.

- [ ] Confirm you never start that FGS in production flows.
- [ ] Prefer removing unused FGS / related permissions via manifest merger `tools:node="remove"` if Play asks for foreground-service justification you do not need.
- [ ] Do **not** add `ACCESS_BACKGROUND_LOCATION` unless you implement a reviewed background feature and pass the background-location declaration.

### 3.5 Fake / incomplete features — **TODO**

| Area | Status | Action |
|------|--------|--------|
| Most datasources | Gated by `useFakeApi == false` | Keep false for store builds |
| **Devices** | Always `FakeDevicesRemoteDataSource` | Menu already hidden until API exists — keep hidden or ship real API before exposing |
| Fake classes in tree | Still compiled | Acceptable if unreachable; do not wire them in release |

- [ ] Smoke-test production build: login, punch, leave, profile photo, attachments, logout.

### 3.6 Secrets & headers — **TODO**

- [ ] Confirm whether production API requires `X-APP-SECRET`. `AppConstants.appSecret` is currently `''`. If the backend enforces it, inject via secure build config before release (do not hardcode in git).
- [ ] Ensure production logging stays off (`LoggingInterceptor.logInRelease` defaults `false`).

### 3.7 Token storage hardening — **TODO (recommended)**

Auth tokens live in **SharedPreferences** (`LocalStorageService`). Not a automatic Play reject, but weak for a credentials-heavy HRM app.

- [ ] Plan migration to encrypted storage (e.g. platform secure storage) in a follow-up release — **do not add a new package without an explicit product decision** (workspace rule).

### 3.8 iOS Firebase (out of Play scope, note)

- [ ] `ios/Runner/GoogleService-Info.plist` is **missing** — fine for Android-only Play upload; required before App Store / iOS Firebase.

---

## 4. Data collection inventory (for Data safety)

Use this when filling the form:

1. **App functions:** HR attendance, mobile GPS punch, leave/late/early-exit, employee directory, profile/avatar, org settings, analytics/crash reporting.  
2. **Permissions (app-declared):** `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`.  
3. **Merged extras:** `AD_ID`, network state, wake lock, install referrer (Firebase/Play services).  
4. **Third parties:** Google (Firebase Analytics, Crashlytics, Maps), LocationIQ, Geoapify, OpenStreetMap Nominatim (with contact email in config).  
5. **User-facing location copy (EN):** “We use your location only to verify your punch.” — keep policy + Data safety aligned with this (foreground only).

---

## 5. Pre-upload test plan

- [ ] `flutter build appbundle --release` succeeds with Maps key + Firebase config.
- [ ] Install release build on a physical device; complete cold start → login → home.
- [ ] Mobile punch: disclosure → permission → map → successful punch; denial path still usable for rest of app.
- [ ] Profile photo: gallery + camera paths; no broad storage permission prompts.
- [ ] Leave attachment open via `url_launcher`.
- [ ] Force a non-fatal/fatal path and confirm Crashlytics in Firebase (release).
- [ ] Confirm Analytics events appear only from release builds.
- [ ] Airplane mode / offline restore paths do not crash.
- [ ] Portrait-only behavior acceptable on phones you support.

---

## 6. Priority order (recommended)

1. ~~Rewrite privacy policy + in-app links + location disclosure + de-hardcode keys~~ **(app done 19 Nov 2026)**  
2. Publish live `privacy-and-policy` page + `#account-deletion` anchor  
3. Rotate geocoder keys; restrict Maps key  
4. Fill Data safety, Ad ID, ads=no, audience, ratings, sign-in demo  
5. Store listing graphics + screenshots  
6. Release AAB + Play App Signing + 16 KB check + package verification  
7. Internal/closed testing track → production  

---

## 7. Explicit non-goals / false alarms

- **SMS / Call Log permissions:** not requested (only `tel` / `sms` / `mailto` intent queries for dialer/mail — OK).  
- **READ_MEDIA_***: intentionally stripped — good for Photo & Video policy.  
- **Fake auth globally:** `useFakeApi` is false — OK for release.  
- **Devices fake backend:** hidden in UI — not a store blocker while hidden.  
- **Target SDK 36:** aligned with current Flutter defaults for Nov 2026.

---

## 8. Owner checklist summary

### Must fix (code / product / legal)

- [x] Privacy policy rewrite (repo: `docs/website/EXISTING_PRIVACY_POLICY.md`) — **publish to live site**
- [x] In-app privacy policy link (Help & Support)
- [x] In-app account deletion path (opens `#account-deletion` web section)
- [x] Location disclosure before system permission
- [x] De-hardcode LocationIQ / Geoapify keys in source
- [ ] Rotate old geocoder keys; restrict Maps key (ops)
- [ ] Demo reviewer credentials (Console)

### Must complete in Play Console

- [ ] Privacy policy URL = `https://brickbox.xyz/privacy-and-policy/`
- [ ] Data safety + deletion URL = `https://brickbox.xyz/privacy-and-policy/#account-deletion`
- [ ] Advertising ID = Yes (Analytics)
- [ ] Ads = No
- [ ] Target audience / Families (not for kids)
- [ ] Content rating
- [ ] Sign-in instructions
- [ ] Package name / developer verification
- [ ] Store listing + feature graphic + screenshots
- [ ] Upload signed AAB; confirm 16 KB + signing

### Nice / follow-up

- [ ] Encrypted token storage
- [ ] Strip unused Geolocator FGS if Play flags it
- [ ] R8/minify + obfuscation mapping upload (optional hardening)
- [ ] Replace default Flutter README before open-sourcing

---

*Updated 19 Nov 2026 after in-repo blocker fixes. Re-check Play Console “Needs attention” and [Play policies](https://developer.android.com/distribute/play-policies) before each submission.*
