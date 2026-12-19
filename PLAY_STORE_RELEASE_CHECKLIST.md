# Pathshala Bondhu – Google Play Release Audit & Checklist

Package: `com.pathshala.bondhu` · Version `1.0.0+1` · Audit date: 2026-12-10
Audited: `AndroidManifest.xml`, `android/app/build.gradle.kts`, `MainActivity.kt`, `pubspec.yaml`, `lib/` (auth, chat, profile, update service, networking, localization).

Legend: 🔴 BLOCKER (likely rejection/suspension) · 🟠 HIGH (likely rejection or warning) · 🟡 RECOMMENDED · ✅ OK

---

## STATUS SNAPSHOT (updated 2026-12-10 after code fixes)

### ✅ Done in code
| Item | What changed |
|------|--------------|
| In-app APK self-update | Removed update dialog/APK download from splash; `app_update_service.dart` now only detects "app was updated" for chat cache reset. Native ABI channel removed from `MainActivity.kt`. |
| Permissions | Manifest now only has `INTERNET` + `POST_NOTIFICATIONS`. Removed `REQUEST_INSTALL_PACKAGES`, `CALL_PHONE`, `CAMERA`, `READ_MEDIA_IMAGES`, storage, `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED`. Chat-background picker is now gallery-only via the system photo picker (no permission code). |
| Cleartext HTTP | `usesCleartextTraffic="false"`; all API URLs switched to `https://pathshalabondhu.top` (3 files); server HTTPS verified. No `http://` URLs remain in `lib/`. |
| Account deletion | Settings → **Delete Account** card re-enabled; opens your deletion URL (`AppLinks.deleteAccountUrl`) / email. Also added to Privacy Policy screen. |
| Privacy policy in-app | Text updated (Firebase, chat, device info, children, deletion) + buttons "View full privacy policy online" and "Request account & data deletion". |
| Consent | Login screen shows "By signing in you agree to Terms & Conditions and Privacy Policy" with links. |
| Chat disabled (v1) | `AppFeatures.chatEnabled = false` in `lib/core/constants/app_features.dart` hides chat everywhere (home icon, teacher/parent chat buttons, routes redirect to dashboard, chat terms section, privacy text). Code is kept; set `true` for v2. **With chat off, the UGC/Report/Block requirement, chat Data-safety rows, and the chat-server check no longer apply for v1.** |
| Chat UGC (v2) | Report flag icon in chat header + long-press received message → report (opens email to support with details). Chat Conduct section added to Terms (EN + BN). |
| Release config | R8 minify + shrink enabled, `proguard-rules.pro` created. |
| Metadata | `appName`, pubspec description fixed. |
| Signing | Upload keystore `android/app/upload-keystore.jks` + `android/key.properties` created (both git-ignored). **Back them up outside the repo now** – losing them blocks updates unless you use Play App Signing reset. |
| Target SDK | `targetSdk = 36` set explicitly in `android/app/build.gradle.kts`. |
| Legal docs | `legal/PRIVACY_POLICY.md`, `legal/ACCOUNT_DELETION.md`, `legal/TERMS_AND_CONDITIONS.md` ready – fill `<placeholders>` and publish as web pages. |
| Central links | `lib/core/constants/app_links.dart` – **edit URLs/email there if yours differ.** |

### 🔎 Final code check (2026-12-10)
- Merged release manifest verified: targetSdk 36, minSdk 24, permissions = INTERNET, POST_NOTIFICATIONS (+ auto-added by Firebase: ACCESS_NETWORK_STATE, WAKE_LOCK, VIBRATE, c2dm RECEIVE), `usesCleartextTraffic=false`, not debuggable, no install/call/camera/media permissions.
- `print()` output silenced in release builds (zone override in `main.dart`).
- `flutter analyze`: 0 errors. Version `1.0.0+1` (bump `+N` for every later upload).
- Live site check: `/privacy-policy`, `/terms`, `/delete-account` still **404** → publish before submitting for review.

### ❗ Your to-do (cannot be done by code)
1. ~~Enable HTTPS~~ ✅ **Verified working** on `pathshalabondhu.top` (valid cert, HTTP/2, LiteSpeed). Remaining HTTPS checks:
   - Make sure the Laravel `.env` has `APP_URL=https://pathshalabondhu.top` so JSON responses (avatars, file/book/PDF URLs) are `https://`, not `http://` (cleartext is blocked in the app; avatar URLs are auto-upgraded in code as a safety net).
   - Chat server check not needed for v1 (chat disabled).
2. **Host 3 public web pages** – currently all three return **404** on the live site (checked 2026-12-10). In Laravel: `Route::view('/privacy-policy','legal.privacy')` etc. Content is in `legal/*.md`. (URLs configurable in `app_links.dart`):
   - `https://pathshalabondhu.top/privacy-policy` (template in §1)
   - `https://pathshalabondhu.top/terms`
   - `https://pathshalabondhu.top/delete-account` (template + form/email in §2)
3. ~~Chat moderation~~ not needed for v1 (chat hidden). For v2: **Backend moderation**: handle chat reports arriving at `azijulhoque076@gmail.com` (change `supportEmail` if you prefer another inbox), and ideally add server-side block/ban of abusive users. Optional but recommended: in-app "Block user" (needs backend API).
4. **Back up** `android/app/upload-keystore.jks` and `android/key.properties` (password) somewhere safe, then build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`. Enrol in Play App Signing on first upload.
5. ~~Target SDK~~ done (36). Just check Play Console shows no target-API warning on upload.
6. **Play Console forms**: Privacy policy URL, Data safety (§5), Data deletion URL, Target audience (18+), Content rating (no user interaction in v1 → answer "No" to users communicating), Ads = No, App access (give demo parent + teacher credentials), store listing/screenshots/icon (§7).
7. **New personal developer account?** Run closed test: 12+ testers for 14 days before production.
8. After first upload, add Play App Signing **SHA-1/SHA-256** to Firebase project (push notifications).
9. Optional hygiene: replace ~160 `print()` calls with `debugPrint`, move token to secure storage.

---

## 0. Original blocker table (for reference; ✅ = fixed in code)

| # | Severity | Issue | Status |
|---|----------|-------|--------|
| 1 | 🔴 | In-app APK self-update | ✅ removed |
| 2 | 🔴 | `REQUEST_INSTALL_PACKAGES` | ✅ removed |
| 3 | 🔴 | Non-working account deletion | ✅ now opens deletion URL – **you must host the page** |
| 4 | 🔴 | No hosted privacy policy URL | ⏳ **you must host** (in-app text updated) |
| 5 | 🔴 | Release signing / proguard | 🟡 proguard added; **you create keystore** |
| 6 | 🟠 | `READ_MEDIA_IMAGES` | ✅ removed |
| 7 | 🟠 | `CALL_PHONE` | ✅ removed |
| 8 | 🟠 | `CAMERA` | ✅ removed (gallery only) |
| 9 | 🟠 | Cleartext HTTP | ✅ fixed (code + server verified) |
| 10 | 🟠 | Chat Report/Block | ✅ N/A for v1 – chat hidden (re-open for v2) |
| 11 | 🟠 | Families/children | ⏳ choose 18+ in Console |
| 12 | 🟡 | Placeholder metadata | ✅ fixed (prints remain) |
| 13 | 🟡 | Token in SharedPreferences | ⏳ optional |

> Sections below are the detailed reference. Where they say "Remove/Add" for items marked ✅ above, that is already done.

---

## 1. Privacy Policy (MANDATORY)

Requirements (Play *User Data* policy):
- Public **active URL** (HTML page, no PDF, no login, no geo-block), entered in Play Console → *App content → Privacy policy*.
- Also **linked inside the app** (you have an in-app screen — also add the same URL, so it matches).
- Must name the developer/app (“Pathshala Bondhu”), a **contact email**, and describe: data collected, how used, sharing with third parties, security, retention & deletion, children's data, user rights.
- Must mention the SDKs actually used: **Firebase Cloud Messaging / Firebase Core (Google)**, Socket.IO chat server (`sys-chatting.whiteorbit.top`), your API server (`pathshalabondhu.top`).

### Data your app actually collects (from code audit)
| Data | Source | Purpose |
|------|--------|---------|
| Name, email, phone, role (parent/teacher) | Login / profile / `edit_profile_screen` | Account, app functionality |
| Student info: name, class, attendance, results, fees, diary, routines | API | App functionality |
| Chat messages (text), conversation list, online/activity status | `chat_service`, `activity_service` | Communication |
| FCM device token (`deviceId` sent at login) | `auth_service` | Push notifications |
| Device info: Android version, ABI, app version | `app_update_service` | Compatibility / update check |
| Photos picked for chat background | `image_picker` (stored locally) | Personalization (local only?) – confirm |
| Auth token, user cache | `SharedPreferences` | Session |

### Privacy-policy template (host this on your website / GitHub Pages / Google Sites)
```
Privacy Policy – Pathshala Bondhu
Effective date: <DATE>

Pathshala Bondhu ("we", "the app") is a school communication app for parents and
teachers, operated by <YOUR NAME / SCHOOL / ORGANIZATION>, <ADDRESS>, Bangladesh.
Contact: <your@email.com>

1. Information we collect
 - Account information provided by your school or by us: name, email, phone number, role.
 - Student information linked to your account: name, class, attendance, exam results,
   fees, routines, diary. This data is entered by the school.
 - Messages you send through in-app chat.
 - Device information: push notification token (Firebase Cloud Messaging), app version,
   Android version, device architecture.
 - Optional photos you pick for chat background (kept on your device only).
We do not collect precise location, contacts, SMS, call logs, or microphone data.

2. How we use information
 To provide school services, show student information to parents, enable teacher–parent
 messaging, send notifications, secure accounts, and fix issues.

3. Sharing
 We do not sell personal data. Data is shared only with: your school/teachers
 (as part of the service), and service providers: Google Firebase (push notifications),
 and our hosting provider. We may disclose data when required by law.

4. Children
 The app is intended for parents/guardians and teachers (18+). Student information is
 provided by the school and accessible only to the linked parent and authorized staff.
 We do not knowingly collect data directly from children.

5. Security
 Data is transmitted over HTTPS and stored on secured servers.

6. Retention & Deletion
 We keep data while your account is active or as required by the school/law.
 You can request deletion of your account and data at:
 https://<your-domain>/delete-account  or by emailing <your@email.com>.
 Requests are processed within <7/30> days. See the deletion page for what is deleted
 and what is retained (e.g. records the school must keep).

7. Your rights
 Access, correct, or delete your data by contacting us.

8. Changes
 We will post updated policies here and update the date.

9. Contact: <your@email.com>
```
**Action items**
- [ ] Host policy at a stable HTTPS URL (e.g. `https://pathshalabondhu.top/privacy-policy`).
- [ ] Update in-app `privacy_policy_screen.dart` text to match (add Firebase, chat, device info, children, deletion URL) and update its hard-coded "Last updated: 25 January 2026".
- [ ] Add an "Open full privacy policy" button using `url_launcher`.
- [ ] Add developer email (contact screen already has `azijulhoque076@gmail.com` / `shakibshovon.10@gmail.com` – use one professional address consistently; Play also shows the contact email publicly).

---

## 2. Account Deletion (MANDATORY since 2024)

Policy: Apps that **allow account creation in-app** must offer in-app deletion + web link. Your app is **login-only** (accounts created by school/admin). Google's guidance: if the app has accounts at all, the **Data deletion URL** field in Play Console → *App content → Data safety → Data deletion* is expected, and your Data Safety form should say users can request deletion. Providing a web request form/email is acceptable for login-only apps. **The current dummy delete button is however misleading – fix it.**

### What you must do
1. **Create a public web page**, e.g. `https://pathshalabondhu.top/delete-account`, containing:
   - App name **Pathshala Bondhu** + developer name (must match Play listing).
   - Steps: "Open this page → fill form (name, registered phone/email, role, student name, reason) → submit" **or** "email <your@email.com> with subject 'Account deletion request'".
   - **What data is deleted** (profile, chat messages, FCM token, device info, …) and **what is kept** and for how long (e.g. academic records held by school for legal reasons).
   - Time frame (e.g. within 7–30 days) and a confirmation email.
   - Must be usable **without logging into the app**, no PDF, no geo-block.
2. **Form backend**: simple form that emails you or stores requests (Google Form is acceptable *if* it's public and branded with the app name — a custom page with a Google Form embed is safest). Verify identity before deletion (OTP/email reply) to prevent abuse.
3. **In-app**: change the Settings → Delete Account button to:
   - Show dialog → "Open deletion request page" → `launchUrl(Uri.parse('https://.../delete-account'), mode: LaunchMode.externalApplication)`; or call a real backend `DELETE /account` endpoint if available.
   - Right now `onPressed: () { Navigator.pop(context); }` does nothing → **reviewers can flag this as non-functional/deceptive.**
4. **Play Console**: *App content → Data safety → Data deletion* → paste URL, and answer "Yes, users can request data deletion".
5. Reference the same URL in the privacy policy (§1).

Sample page text:
```
Delete your Pathshala Bondhu account (com.pathshala.bondhu)
Developer: <name>
To request deletion of your account and associated data:
 1. Fill out the form below, or email <your@email.com> from your registered email.
 2. We verify your identity and process within 30 days.
Deleted: profile details, chat messages, push token, device info.
Retained (if applicable): school academic/fee records required by the institution or law.
Partial deletion (e.g. chat only) also available on request.
```

---

## 3. Consent & Disclosure requirements

| Item | Status | Action |
|------|--------|--------|
| Prominent disclosure + consent before collecting personal data | 🟠 | Add a first-launch/login consent line: "By logging in you agree to the Terms & Privacy Policy" with tappable links (login screen). Don't pre-tick. |
| Runtime notification permission (Android 13+) | ✅ handled in `notification_permission_provider.dart` | Ask in context (after explaining benefit), don't block app if denied. |
| Terms & Conditions screen | ✅ exists (`terms_conditions_screen.dart`) | Review content; add UGC/chat conduct rules + report/ban consequences. |
| Parental / school consent for student data | 🟠 | Policy/Terms must state the school authorizes the app and parents consent for viewing their child's records. Keep proof/agreement with schools. |
| Firebase Analytics / Crashlytics | ✅ not used (only core + messaging) | If you add them later, update Data Safety and policy. |
| Ads | ✅ none | Select "No ads" in Console. |

---

## 4. Target audience, Families & Education
- School app with student data → In Play Console *Target audience*, choose **18+ (or 13+... avoid <13)**. If you select children under 13, the **Families Policy** applies (certified SDKs only, no Firebase messaging IDs without compliance, etc.) – avoid it. Describe in the store listing that it's for **parents & teachers**.
- Category: **Education** (or Parenting). Content rating questionnaire: no violence/sexual/gambling; mention **user interaction (chat)** = Yes.
- Because of chat: answer **"Users can interact/communicate"** = Yes in the content rating questionnaire.

---

## 5. Data Safety form (Play Console → App content)
Answer consistently with the code. Suggested answers:

| Data type | Collected | Shared | Purpose | Optional? | Encrypted in transit |
|-----------|-----------|--------|---------|-----------|----------------------|
| Name | Yes | No | App functionality, Account mgmt | Required | **Yes (only after switching to HTTPS!)** |
| Email address | Yes | No | App functionality, Account mgmt | Required | Yes |
| Phone number | Yes | No | App functionality | Required | Yes |
| User IDs (account IDs) | Yes | No | App functionality | Required | Yes |
| ~~Messages (in-app chat)~~ | **Not collected in v1 – do NOT declare** | | | | |
| Photos (only if uploaded to server – check; background image appears local) | No/Yes | No | – | Optional | Yes |
| Device or other IDs (FCM token) | Yes | Yes→*Google/Firebase = service provider* (Google treats it as processed on your behalf – not "shared") | App functionality (notifications) | Required | Yes |
| App info & performance (version/ABI check) | Yes | No | App functionality | Required | Yes |
| Education data (grades, attendance – list under "Other info"/"Other") | Yes | No | App functionality | Required | Yes |

- Data deletion: **Yes, users can request deletion** → add URL (§2).
- Security practices: ✅ encrypted in transit (after HTTPS), ✅ users can request deletion, ✅ follows Families? **No**.
- Mismatches between Data Safety and actual behaviour (including SDK behaviour) = common rejection cause. `firebase_messaging` collects Installation ID/FCM token; `device_info_plus`, `package_info_plus` read device/app info (declare "Device or other IDs/App info").

---

## 6. Build & Signing (technical blockers)
- [ ] Generate upload key:
  `keytool -genkey -v -keystore ~/pathshala-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- [ ] Create `android/key.properties` (already git-ignored ✅) with `storePassword, keyPassword, keyAlias, storeFile`. **Backup keystore safely – losing it blocks updates** (Play App Signing recommended: enroll when uploading).
- [ ] Build **AAB**, not APK: `flutter build appbundle --release` (APK upload isn't accepted for new apps).
- [ ] `build.gradle.kts`: set `isMinifyEnabled = true`, `isShrinkResources = true` (smaller, obfuscated) and add `android/app/proguard-rules.pro` (currently **missing**, referenced file). Test release build thoroughly (Firebase, socket.io, Dio). Upload `--obfuscate --split-debug-info` symbols if used.
- [ ] **Target API**: Play requires new apps/updates to target the latest-required API (API 35 as of Aug 2025; **API 36 required from Aug 2026**). Your `compileSdk=36`; `targetSdk = flutter.targetSdkVersion` → run `flutter upgrade` and confirm targetSdk ≥ **36** (check with `aapt dump badging` on the AAB or Play Console pre-launch report).
- [ ] **16 KB page-size support** (required for apps targeting Android 15+): NDK 27 and recent Flutter OK; verify native plugins (`flutter_image_compress`, etc.) are updated: `flutter pub upgrade`. Check with Android Studio *APK Analyzer* → Alignment.
- [ ] `versionCode`/`versionName`: pubspec `1.0.0+1` OK for first upload; increment `+N` every upload.
- [ ] Remove `android:usesCleartextTraffic="true"` (after HTTPS).
- [ ] Remove `android:screenOrientation="portrait"` forced? Not a blocker (just large-screen quality warning). Consider allowing rotation for tablets/foldables (Android 16 ignores orientation locks on large screens).
- [ ] Make sure `google-services.json` matches package `com.pathshala.bondhu` and, in Firebase console, add the **Play App Signing SHA-1/SHA-256** after first upload.
- [ ] Remove/ignore the unused `change_app_package_name` dev dependency from release flow (dev only, fine).
- [ ] Firebase API keys in `firebase_options.dart`/`google-services.json`: restrict keys by package + SHA in Google Cloud Console.

### Cleaned permission list (recommended manifest)
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<!-- WAKE_LOCK & RECEIVE_BOOT_COMPLETED are added automatically by plugins if needed; remove if you don't need them -->
```
Remove: `REQUEST_INSTALL_PACKAGES`, `CALL_PHONE`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `CAMERA` (unless kept deliberately). Keep `<queries>` for `tel`, `https`, `mailto` (add `mailto`; `vnd.youtube`/`PROCESS_TEXT` only if used).
Also `MainActivity` is the only exported activity ✅; `FlutterFirebaseMessagingReceiver exported=true` is the plugin default.

---

## 7. Store listing assets & Console forms
- [ ] App name (≤30 chars): "Pathshala Bondhu" – no keyword stuffing/misleading claims.
- [ ] Short description (≤80), full description (≤4000) – accurately describe features; mention it requires an account issued by the school (**very important**, otherwise reviewers can't log in and reject as "broken").
- [ ] **Test credentials for reviewers** (Play Console → *App content → App access*): provide working demo **parent** and **teacher** login (and keep backend online). Missing this is the #1 rejection for login-only apps.
- [ ] Icon 512×512 PNG (32-bit, ≤1 MB) – no misleading badges; Feature graphic 1024×500; ≥2 phone screenshots (use 4–8 real screenshots, no device frames with fake text). Check `assets/images/app_logo.png` is square & high-res (adaptive icon uses it as foreground with padding 0 → may be cropped; keep safe zone).
- [ ] Don't use another brand/school logos without permission; Unsplash images on home screen (`home_screen.dart`) are fine licence-wise but remote hotlinking is fragile – bundle your own.
- [ ] Contact details: email (verified), website (recommended), phone optional.
- [ ] Content rating questionnaire (IARC), Target audience, News app = No, COVID = No, Government app = No, Financial features = No (fees are viewed only? If you allow paying fees in-app, declare it; currently view-only → verify), Health = No, **Advertising ID declaration**: No (check merged manifest: `firebase_messaging` doesn't add AD_ID; confirm after build in *App content → Advertising ID*).
- [ ] Select countries (Bangladesh etc.).
- [ ] **New personal developer accounts (created after Nov 2023)**: must run a **closed test with ≥12 testers opted-in for 14 continuous days** before production access. Organization accounts are exempt. Also verify developer identity (ID + phone + address; D-U-N-S for org).
- [ ] Declare if the app is for a specific institution (mention schools).
- [ ] Release notes in each language.

---

## 8. Code quality / policy hygiene to fix before upload
- [ ] Replace all `print(...)` (e.g. `app_update_service.dart`) with `debugPrint` guarded by `kDebugMode`; never log tokens/PII.
- [ ] `lib/shared/utils/app_constants.dart` → `appName = 'School Management'` update to "Pathshala Bondhu".
- [ ] `pubspec.yaml` description update.
- [ ] Two different base-URL files (`api_endpoints.dart`, `api_constants.dart`) + 3 chat services each hardcode hosts; centralize and use HTTPS. Chat server `sys-chatting.whiteorbit.top` already HTTPS ✅. **Mixed-ownership domains** (`whiteorbit.top`) must appear in the privacy policy as your processor.
- [ ] Website `pathshalabondhu.top` must be live, with a privacy policy, deletion page, and ideally an About/contact page (Play checks that the developer website works).
- [ ] Test on Android 13/14/15/16 (permission flows, notification denial, back-navigation).
- [ ] Handle offline & server errors gracefully (reviewers test on poor networks; the `no_internet.gif` screen ✅).
- [ ] Verify no crashes in Play **Pre-launch report** (fix before promoting to production; crash rate / ANR thresholds affect visibility).
- [ ] Contact Us screen: phone numbers/emails should be real & monitored.
- [ ] Verify force-update logic is removed/disabled on Play build (a dialog directing users to an external APK = rejection). If you want update prompts, link to `https://play.google.com/store/apps/details?id=com.pathshala.bondhu` or use `in_app_update`.

---

## 9. UGC / chat compliance (details) — ONLY for v2; chat is disabled in v1
Required by *User Generated Content* policy for apps with chat:
- [ ] Terms of use that prohibit objectionable content (add to `terms_conditions_screen`).
- [ ] **Report message/user** action in chat UI + backend moderation queue.
- [ ] **Block user** option (or restrict chat to verified teacher↔parent pairs and document it – the latter reduces risk, but a report button is still recommended).
- [ ] Ability to act on reports (mute/ban accounts) and a response SLA.
- [ ] If images/files can be sent in chat, apply the same + photo policy (currently only text/background found).

---

## 10. Final pre-submission checklist (tick in order)
1. [ ] Remove APK self-update flow (§0-1) and `REQUEST_INSTALL_PACKAGES`.
2. [ ] Switch to HTTPS everywhere; disable cleartext.
3. [ ] Trim permissions (§6).
4. [ ] Build real account-deletion flow + public URL (§2).
5. [ ] Publish privacy policy URL and update in-app policy (§1).
6. [ ] Add consent line at login with links (§3).
7. [ ] Add chat Report/Block + terms (§9).
8. [ ] Signing, minify, AAB, target SDK 36, 16 KB check (§6).
9. [ ] Create store listing assets, test accounts, app-access instructions (§7).
10. [ ] Complete Data safety, content rating, target audience, ads, advertising ID declarations (§4, §5, §7).
11. [ ] Run closed test (12 testers × 14 days if personal account), check pre-launch report.
12. [ ] Submit for production; keep backend and demo credentials alive during review (typically 1–7 days).

### Official references
- User Data / Privacy Policy: https://support.google.com/googleplay/android-developer/answer/10144311
- Account deletion requirements: https://support.google.com/googleplay/android-developer/answer/13327111
- Device & Network Abuse (self-update): https://support.google.com/googleplay/android-developer/answer/9888379
- UGC policy: https://support.google.com/googleplay/android-developer/answer/9876937
- Photo/Video permissions: https://support.google.com/googleplay/android-developer/answer/14115180
- Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
- Target API requirements: https://support.google.com/googleplay/android-developer/answer/11926878
- Testing requirements for new personal accounts: https://support.google.com/googleplay/android-developer/answer/14151465

> Note: policy deadlines (target API, testing rules) change — re-confirm in Play Console's *Policy status* page before submitting. This audit was based on static code review; `ios/` was not audited.
