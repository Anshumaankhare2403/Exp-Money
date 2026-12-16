# Android Compatibility & Security — ExpMoney

## 1. Supported Android Versions
- **`minSdkVersion`: `24`** (Android 7.0 Nougat)
- **`compileSdkVersion` / `targetSdkVersion`: `36`** (Android 16) via `flutter.compileSdkVersion` and `flutter.targetSdkVersion` in [build.gradle.kts](../android/app/build.gradle.kts).
- **Verified Range:** Built and inspected for **Android 13 (API 33) through Android 16 (API 36)** and forward-compatible with **Android 17 (API 37)**.

---

## 2. Permissions & Cloud Privacy Boundaries

1. **HTTPS Networking Only (`INTERNET`):**
   - [main/AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml) declares `android.permission.INTERNET` for Firebase Authentication, Google Sign-In, and Cloud Firestore sync while setting `android:usesCleartextTraffic="false"`.
2. **Per-User Firestore Isolation:**
   - Cloud data is stored strictly under `users/{uid}/expenses/*` and `users/{uid}/budgets/*` and protected by authenticated Firestore rules (`request.auth != null && request.auth.uid == userId`).
3. **Android OS Auto Backup Disabled:**
   - `android:allowBackup="false"`, [backup_rules.xml](../android/app/src/main/res/xml/backup_rules.xml), and [data_extraction_rules.xml](../android/app/src/main/res/xml/data_extraction_rules.xml) prevent implicit OS-level unencrypted/uncontrolled database snapshots outside ExpMoney's sync & SAF controls.
4. **Zero Storage Permissions (Scoped Storage + SAF):**
   - No `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, or `MANAGE_EXTERNAL_STORAGE` permissions are declared.
   - All `.db`, `.csv`, and `.xlsx` exports/imports run through Android Storage Access Framework intents (`OPEN_DOCUMENT`, `CREATE_DOCUMENT`, `OPEN_DOCUMENT_TREE`).

---

## 3. Adaptive Launcher Icons & Cold-Start Splash

- **Adaptive Icon (Android 8+ / API 26+):** [ic_launcher.xml](../android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml) combines `#8BBBC9` background ([colors.xml](../android/app/src/main/res/values/colors.xml)) with safe-zone-padded cream wordmark [ic_launcher_foreground.png](../android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png).
- **Light & Pure-Black Dark Splash (API `< 31` & `31+`):**
  - Light: `#8BBBC9` (`@color/brand_blue`) background via [values-v31/styles.xml](../android/app/src/main/res/values-v31/styles.xml) and [drawable/launch_background.xml](../android/app/src/main/res/drawable/launch_background.xml).
  - Dark: Pure `#000000` (`@android:color/black`) background via [values-night-v31/styles.xml](../android/app/src/main/res/values-night-v31/styles.xml) and [drawable-night/launch_background.xml](../android/app/src/main/res/drawable-night/launch_background.xml).

---

## 4. Conditional Google Services & Release Hardening

- **Graceful `google-services.json` Hook:** [settings.gradle.kts](../android/settings.gradle.kts) registers `com.google.gms.google-services` (`4.4.4`), and [build.gradle.kts](../android/app/build.gradle.kts) applies it automatically whenever `android/app/google-services.json` is present.
- **R8 Shrinking:** Enabled in release builds (`isMinifyEnabled = true`, `isShrinkResources = true`) with keep rules for Flutter, `sqflite`, `file_picker`, Firebase, and Google Play Services in [proguard-rules.pro](../android/app/proguard-rules.pro).
- **16 KB Page-Size Alignment (Android 15+):** Verified with `zipalign -c -P 16 4` on `app-release.apk`.
- **Windows Cross-Drive Kotlin Note:** [gradle.properties](../android/gradle.properties) sets `kotlin.incremental=false` to avoid Kotlin 2.4.0 incremental cache errors across `C:\` and `D:\`.
