# Kinetic — Athletic Performance Production Deployment Runbook

This runbook documents exact CLI commands and environment secrets required to deploy the **Supabase** backend and build signed **Android (`.aab`)** and **iOS (`.ipa`)** production releases.

---

## 1. Prerequisites

- Flutter `stable` SDK (`dart` + `flutter`)
- [Supabase CLI](https://supabase.com/docs/guides/cli) (`supabase`)
- OpenJDK 17 (`keytool` for Android keystore generation)
- Xcode 16+ & CocoaPods (macOS only, for iOS `.ipa` archiving)

---

## 2. Supabase Database & Storage Deployment

### 2.1 Link project & push ordered SQL migrations
```bash
supabase login
supabase link --project-ref <YOUR_PROJECT_REF>

# Push all ordered migrations in supabase/migrations/
supabase db push
```

*(Alternatively, run [combined_setup.sql](supabase/combined_setup.sql) followed by [seed.sql](supabase/seed.sql) in the Supabase SQL Editor if provisioning a fresh project manually.)*

### 2.2 Apply catalog seed (12 Athlete Programs, 80+ Exercises, Skill Trees, MMA Tutorials)
```bash
psql "$SUPABASE_DB_URL" -f supabase/seed.sql
```

### 2.3 Verify RLS & Private Storage Audit
All 12 tables in `public` enforce Row Level Security (`ENABLE ROW LEVEL SECURITY`):
- Public read-only catalogs: `exercises`, `athlete_programs`, `skill_nodes`, `mma_tutorials`.
- Strict user-owned tables (`auth.uid() = user_id` / parent workout ownership): `profiles`, `workouts`, `workout_sets`, `saved_meals`, `meal_logs`, `user_skill_progress`, `custom_workouts`, `custom_workout_exercises`.
- Storage bucket `meal-photos` is **private** (`public = false`) with per-user folder policies (`(storage.foldername(name))[1] = auth.uid()::text`).

---

## 3. Supabase Edge Functions & Secrets

Never place secret API keys in `/app/lib`. Configure third-party nutrition and vision keys strictly in Supabase Edge Function secrets:

```bash
# 1. Configure Edge Function secrets
supabase secrets set \
  USDA_FDC_API_KEY="<your-usda-fdc-key>" \
  VISION_LLM_API_URL="<your-vision-endpoint-url>" \
  VISION_LLM_API_KEY="<your-vision-api-key>"

# 2. Deploy all Edge Functions
supabase functions deploy exercise-sync
supabase functions deploy lookup-food
supabase functions deploy analyze-meal-photo
supabase functions deploy delete-account
```

### 1-Tap Account Deletion Compliance
`delete-account` (`supabase/functions/delete-account/index.ts`) verifies the caller's Bearer JWT, deletes every object under `<user_id>/` inside `meal-photos`, and calls `adminClient.auth.admin.deleteUser(user.id)` (cascading deletes across all user tables), satisfying Apple App Store and Google Play account-deletion requirements.

---

## 4. Android Production Release (`.aab`, API 36, 16 KB Pages, R8)

`app/android/app/build.gradle.kts` is configured for:
- `compileSdk = 36`, `targetSdk = 36` (Android 16), `minSdk = 26`
- `packaging.jniLibs.useLegacyPackaging = false` (16 KB memory page-size ELF alignment)
- Edge-to-edge display (`WindowCompat.setDecorFitsSystemWindows(window, false)` + `SystemUiMode.edgeToEdge`)
- R8 code shrinking & resource shrinking (`app/android/app/proguard-rules.pro`)
- Environment-variable keystore signing (`ANDROID_KEYSTORE_*` or `KEYSTORE_*`)

### 4.1 Generate an upload keystore (first time only)
```bash
keytool -genkey -v -keystore release-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias kinetic-upload
```

### 4.2 Build signed `.aab` locally
```bash
export ANDROID_KEYSTORE_PATH="/absolute/path/to/release-keystore.jks"
export ANDROID_KEYSTORE_PASSWORD="<keystore-password>"
export ANDROID_KEY_ALIAS="kinetic-upload"
export ANDROID_KEY_PASSWORD="<key-password>"

cd app
flutter build appbundle --release \
  --dart-define=SUPABASE_URL="https://<project-ref>.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="<supabase-anon-or-publishable-key>"
```

Output bundle: `app/build/app/outputs/bundle/release/app-release.aab`.

---

## 5. iOS Production Release (`.ipa`, HealthKit, Camera, Photo Library)

`app/ios/Runner/Info.plist` includes usage descriptions for Camera, Photo Library, and HealthKit (`NSHealthShareUsageDescription`, `NSHealthUpdateUsageDescription`), plus `ITSAppUsesNonExemptEncryption = false`. HealthKit entitlements live in `app/ios/Runner/Runner.entitlements`, and App Store export settings live in `app/ios/ExportOptions.plist`.

### Build `.ipa` on macOS
```bash
cd app
flutter pub get
flutter build ipa --release \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define=SUPABASE_URL="https://<project-ref>.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="<supabase-anon-or-publishable-key>"
```

Output archive: `app/build/ios/ipa/*.ipa`.

---

## 6. GitHub Actions CI/CD Secrets

CI runs on every push/PR to `main` (`.github/workflows/ci.yml`). Pushing a version tag (`git tag v1.0.0 && git push origin v1.0.0`) triggers `.github/workflows/release.yml` to build and attach Android `.aab` and iOS artifacts to a GitHub Release.

Configure these **Repository Secrets** in GitHub (`Settings -> Secrets and variables -> Actions`):

| Secret | Required For | Description |
| :--- | :--- | :--- |
| `SUPABASE_URL` | Android & iOS | Project HTTPS URL (`https://<ref>.supabase.co`) |
| `SUPABASE_ANON_KEY` | Android & iOS | Public anon / publishable client key |
| `ANDROID_KEYSTORE_BASE64` | Android signed `.aab` | `base64 -w 0 release-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Android signed `.aab` | Keystore password |
| `ANDROID_KEY_ALIAS` | Android signed `.aab` | Key alias (e.g., `kinetic-upload`) |
| `ANDROID_KEY_PASSWORD` | Android signed `.aab` | Key password |
| `IOS_BUILD_CERTIFICATE_BASE64` | Signed iOS `.ipa` | Base64-encoded Apple Distribution `.p12` |
| `IOS_P12_PASSWORD` | Signed iOS `.ipa` | `.p12` export password |
| `IOS_KEYCHAIN_PASSWORD` | Signed iOS `.ipa` | Temporary CI keychain password |
| `IOS_PROVISIONING_PROFILE_BASE64` | Signed iOS `.ipa` | Base64-encoded `.mobileprovision` |

*(If iOS signing secrets are omitted, `.github/workflows/release.yml` falls back to producing `Runner-ios-unsigned.tar.gz` via `flutter build ios --release --no-codesign`.)*
