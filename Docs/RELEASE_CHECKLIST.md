# TaskFlow Mobile — Release Readiness & Rollback Checklist

## 1. Production Environment Configuration

Environment values are injected strictly at build time via `--dart-define` with **zero embedded secrets** in the repository or binary:

| Flag | Purpose | Example |
|---|---|---|
| `APP_ENV` | Target environment (`development`, `staging`, `production`) | `--dart-define=APP_ENV=production` |
| `API_BASE_URL` | Authoritative backend API v1 base URL (must use `https://` in production) | `--dart-define=API_BASE_URL=https://api.taskflow.example.com/api/v1` |

### Build Commands

**Android Release APK:**
```bash
cd mobile
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.taskflow.example.com/api/v1
```

**Android App Bundle (Play Store):**
```bash
cd mobile
flutter build appbundle --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.taskflow.example.com/api/v1
```

**iOS Release Archive (macOS / Xcode):**
```bash
cd mobile
flutter build ipa --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.taskflow.example.com/api/v1
```

---

## 2. Signing & Security Configuration

- **Android Signing**:
  - `mobile/android/app/build.gradle.kts` reads `mobile/android/key.properties` if present.
  - `key.properties` and keystore files (`*.jks`, `*.keystore`) are excluded in `mobile/.gitignore` and must never be committed.
  - Required `mobile/android/key.properties` keys:
    ```properties
    storePassword=<keystore-password>
    keyPassword=<key-password>
    keyAlias=<key-alias>
    storeFile=<path-to-keystore.jks>
    ```
  - Update `applicationId` in `mobile/android/app/build.gradle.kts` from `com.example.mobile` to the organization's production bundle ID before Play Store submission.
- **iOS Signing**:
  - Configure the production Bundle Identifier (`PRODUCT_BUNDLE_IDENTIFIER`) and distribution provisioning profile in Xcode (`mobile/ios/Runner.xcworkspace`) prior to TestFlight/App Store upload.
- **Manifest & Entitlements**:
  - `android.permission.INTERNET` is declared in `mobile/android/app/src/main/AndroidManifest.xml`.
  - `android:allowBackup="false"` is enabled to prevent unencrypted cloud backups of local cache/session state.

---

## 3. Privacy & Data Handling Disclosures

- **Authentication Tokens**: Sanctum bearer tokens are stored exclusively via `flutter_secure_storage` (iOS Keychain with `first_unlock` accessibility; Android EncryptedSharedPreferences).
- **Local Cache**: Only non-sensitive read-only task, project, and dashboard summaries are cached via `SharedPreferences`. All `taskflow_cache_*` entries are cleared on logout.
- **Logging**: `AppLogger.debug` and `AppLogger.info` are gated behind `kDebugMode` and do not emit tokens or passwords in release builds.
- **Third-Party SDKs**: No analytics, advertising, or crash-tracking SDKs are embedded in the MVP build.

---

## 4. Release Quality Gate

Before tagging or publishing a release candidate, run:

```bash
cd mobile
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

All checks must pass with **0 formatting diffs**, **0 analyzer issues**, and **100% test pass rate**.

---

## 5. Known Limitations (MVP Scope)

- **Read-Only Offline Mode**: Previously loaded Dashboard, Projects, and Tasks remain viewable offline with an explicit offline indicator, but creating, editing, deleting, or toggling task status requires an active network connection (no background sync queue).
- **Out-of-Scope Features**: Teams/roles, push notifications, WebSockets/real-time updates, file attachments, recurring tasks, and soft deletes are intentionally excluded per `Docs/ROADMAP.md`.
- **Forgot Password**: Password reset entry relies on the backend endpoint availability (`POST /auth/forgot-password`).

---

## 6. Rollback Checklist

If a critical regression or contract mismatch is discovered after release:

1. **Halt Rollout**: Pause staged rollout in Google Play Console / App Store Connect immediately.
2. **Assess Scope**: Identify whether the issue is client-side (UI/routing/cache) or server-side (API contract mismatch).
3. **Backend Mitigation**: If caused by a backend response change, revert the backend deployment or restore backward-compatible response fields per `backend/taskflow_backend_docs/API_CONTRACT.md`.
4. **Client Rollback / Hotfix**:
   - Promote the previous known-good release build or revert the offending commit on `main`.
   - Bump `version:` (`1.0.0+N`) in `mobile/pubspec.yaml` and rebuild using the production `--dart-define` flags.
5. **Post-Incident**: Add a regression test in `mobile/test/` covering the failure mode before re-releasing.

