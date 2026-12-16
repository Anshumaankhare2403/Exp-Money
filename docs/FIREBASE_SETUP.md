# Firebase Auth & Cloud Firestore Setup Guide — ExpMoney

ExpMoney ships with all Firebase Auth (Email/Password + Google Sign-In), Cloud Firestore sync, and Gradle hooks pre-configured. Because `google-services.json` is specific to your Firebase project, drop your project file in place to activate live Firebase connections.

---

## 1. Create a Firebase Project & Android App
1. Open the [Firebase Console](https://console.firebase.google.com/) and create (or select) a project.
2. Click **Add app → Android**:
   - **Android package name:** `com.expmoney.exp_money` (matches [build.gradle.kts](../android/app/build.gradle.kts))
   - **App nickname:** `ExpMoney`
   - **Debug signing certificate SHA-1** (required for Google Sign-In!):
     Run from `d:\Exp-Money\android` on Windows:
     ```powershell
     .\gradlew signingReport
     ```
     Copy the `SHA1` (and `SHA-256`) under `Variant: debug` and paste into Firebase Project Settings → Your Android app → **Add fingerprint**.
3. Download **`google-services.json`** and place it at:
   ```text
   android/app/google-services.json
   ```
   > `android/app/build.gradle.kts` automatically applies `com.google.gms.google-services` as soon as `google-services.json` exists.

*(Optional: If using FlutterFire CLI instead, run `dart pub global activate flutterfire_cli` and `flutterfire configure --project=<your-project-id>`.)*

---

## 2. Enable Authentication Providers
In **Firebase Console → Authentication → Sign-in method**:
1. Enable **Email/Password** (leave Email link optional).
2. Enable **Google** and choose your project support email.
   - Ensure your Android app SHA-1 is added in Project Settings so Google Sign-In issues valid `idToken` credentials.

---

## 3. Enable Cloud Firestore & Security Rules
In **Firebase Console → Firestore Database → Create database** (Production mode), then deploy these strict per-user security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

These rules guarantee that each signed-in user can read and write **only** their own `users/{uid}/expenses/*` and `users/{uid}/budgets/*` documents.

---

## 4. Verify & Rebuild
```powershell
flutter clean
flutter pub get
flutter build apk --release
```
Once `android/app/google-services.json` is present, launch the app to sign in with Email/Password or Google and sync expenses & monthly budgets across devices.
