# Flutter & Android Embedding keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Keep JNI / reflection entry points used by SQLite & FilePicker plugins
-keep class com.tekartik.sqflite.** { *; }
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# Firebase & Google Play Services / Credential Manager keep rules
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-keepattributes Signature,InnerClasses,EnclosingMethod
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
