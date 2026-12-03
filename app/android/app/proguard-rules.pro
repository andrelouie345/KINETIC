# Flutter & Kinetic Editorial ProGuard / R8 Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Keep Drift / sqlite3 JNI bindings intact
-keep class org.sqlite.** { *; }
-keep class eu.simonbinder.sqlite3.** { *; }
-dontwarn org.sqlite.**

# Keep Android Health Connect classes intact
-keep class androidx.health.connect.client.** { *; }
-dontwarn androidx.health.connect.client.**

# Keep Mobile Scanner / ML Kit barcode models intact
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Strip verbose debug logs in production builds
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
