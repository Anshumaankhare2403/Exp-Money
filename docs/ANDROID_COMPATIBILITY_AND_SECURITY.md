# Android Compatibility & Security — ExpMoney

## 1. Supported Android Versions
- **`minSdkVersion`: `24`** (Android 7.0 Nougat)
- **`compileSdkVersion` / `targetSdkVersion`: `36`** (Android 16) via `flutter.compileSdkVersion` and `flutter.targetSdkVersion` in [build.gradle.kts](../android/app/build.gradle.kts).
- **Verified Range:** Built and inspected for **Android 13 (API 33) through Android 16 (API 36)** and forward-compatible with **Android 17 (API 37)**.

---

## 2. Zero-Internet & Zero-Cloud Enforcement

1. **Release Manifest Stripping:**
   - [main/AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml) omits `android.permission.INTERNET` and sets `android:usesCleartextTraffic="false"`.
   - [release/AndroidManifest.xml](../android/app/src/release/AndroidManifest.xml) declares `<uses-permission android:name="android.permission.INTERNET" tools:node="remove" />` so transitive libraries cannot inject `INTERNET` into release builds.
   - `src/debug/AndroidManifest.xml` and `src/profile/AndroidManifest.xml` retain `INTERNET` solely for Flutter DevTools / hot reload in non-release builds.
2. **Android Cloud Auto Backup Disabled:**
   - `android:allowBackup="false"`, [backup_rules.xml](../android/app/src/main/res/xml/backup_rules.xml) (API `< 31`), and [data_extraction_rules.xml](../android/app/src/main/res/xml/data_extraction_rules.xml) (API `31+`) exclude all app databases, files, and preferences from Google Drive cloud backup and device-to-device transfer.
3. **Zero Storage Permissions (Scoped Storage + SAF):**
   - No `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, or `MANAGE_EXTERNAL_STORAGE` permissions are declared.
   - All `.db`, `.csv`, and `.xlsx` exports/imports run through Android Storage Access Framework intents (`OPEN_DOCUMENT`, `CREATE_DOCUMENT`, `OPEN_DOCUMENT_TREE`).

---

## 3. Adaptive Launcher Icons & Cold-Start Splash

- **Adaptive Icon (Android 8+ / API 26+):** [ic_launcher.xml](../android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml) combines `#8BBBC9` background ([colors.xml](../android/app/src/main/res/values/colors.xml)) with safe-zone-padded cream wordmark [ic_launcher_foreground.png](../android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png).
- **Legacy Icons:** `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`.
- **Light & Pure-Black Dark Splash (API `< 31` & `31+`):**
  - Light: `#8BBBC9` (`@color/brand_blue`) background via [values-v31/styles.xml](../android/app/src/main/res/values-v31/styles.xml) and [drawable/launch_background.xml](../android/app/src/main/res/drawable/launch_background.xml).
  - Dark: Pure `#000000` (`@android:color/black`) background via [values-night-v31/styles.xml](../android/app/src/main/res/values-night-v31/styles.xml) and [drawable-night/launch_background.xml](../android/app/src/main/res/drawable-night/launch_background.xml).

---

## 4. Release Build Hardening & Verification

- **R8 Code Shrinking & Resource Shrinking:** Enabled in release builds (`isMinifyEnabled = true`, `isShrinkResources = true`) with explicit Flutter, `sqflite`, and `file_picker` keep rules in [proguard-rules.pro](../android/app/proguard-rules.pro).
- **16 KB Page-Size Alignment (Android 15+):** Verified with `zipalign -c -P 16 4` on `app-release.apk`.
- **Windows Cross-Drive Kotlin Note:** [gradle.properties](../android/gradle.properties) sets `kotlin.incremental=false` to avoid Kotlin 2.4.0 incremental cache `IllegalArgumentException: this and base files have different roots` when the repository resides on `D:\` and Pub Cache resides on `C:\`.
