# Firebase Analytics & Crashlytics Setup

Complete these steps **before** shipping a release build. The app starts without
Firebase config (degraded mode), but Analytics and Crashlytics stay inactive
until the files below are in place.

## 1. Create / open a Firebase project

1. Open [Firebase Console](https://console.firebase.google.com)
2. Create a project (e.g. **Brickbox HRM**) or select an existing one
3. Enable **Google Analytics** when prompted
4. In the project, enable **Crashlytics** (Build → Crashlytics → Get started)

## 2. Register the Android app

| Field | Value |
|-------|-------|
| Package name | `com.hrm.brickbox` |

1. Download `google-services.json`
2. Place it at: `android/app/google-services.json`
3. Confirm the JSON `client` entry uses **exactly** `com.hrm.brickbox`
   (not `hrm.brickbox`). Extra wrong package entries are harmless but confusing —
   remove unused Android apps from the Firebase console if you registered one by mistake.

## 3. Register the iOS app

| Field | Value |
|-------|-------|
| Bundle ID | `com.hrm.brickbox` |

1. Download `GoogleService-Info.plist`
2. Place it at: `ios/Runner/GoogleService-Info.plist`
3. Open `ios/Runner.xcworkspace` in Xcode
4. Drag `GoogleService-Info.plist` into the **Runner** group (Target Membership: Runner)

## 4. After adding config files

```bash
flutter pub get
cd ios && pod install && cd ..
flutter run
```

### Note on debug vs release

Analytics and Crashlytics **collection is release-only** (`kReleaseMode`).
`flutter run` (debug) initializes Firebase but does **not** upload events or
crashes. To verify telemetry, use a release build:

```bash
flutter run --release
```

Optional Analytics DebugView (release build + adb flag):

```bash
adb shell setprop debug.firebase.analytics.app com.hrm.brickbox
```

Then open Firebase Console → Analytics → DebugView.

### Verify Crashlytics

Use a release build, trigger a real crash path (or a temporary
`FirebaseCrashlytics.instance.crash()`), restart the app, and check
Firebase Console → Crashlytics (reports often appear after the next cold start).

## 5. Release notes

- **iOS**: Ensure dSYM upload is enabled for Crashlytics (FlutterFire Gradle /
  CocoaPods Crashlytics run script usually handles this for release archives).
- Do **not** commit fake/placeholder config files. Real Firebase config files
  from your console are safe to commit for this app (they are not secret keys
  in the same sense as API tokens, but treat them as project-specific).
