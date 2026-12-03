import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keyProperties = Properties().apply {
    val keyPropsFile = rootProject.file("key.properties")
    if (keyPropsFile.exists()) {
        keyPropsFile.inputStream().use { load(it) }
    }
}

fun releaseConfigValue(envPrimary: String, envSecondary: String, propKey: String): String? =
    System.getenv(envPrimary)?.takeIf { it.isNotBlank() }
        ?: System.getenv(envSecondary)?.takeIf { it.isNotBlank() }
        ?: keyProperties.getProperty(propKey)?.takeIf { it.isNotBlank() }

val releaseStorePath = releaseConfigValue("ANDROID_KEYSTORE_PATH", "KEYSTORE_PATH", "storeFile")
val releaseStorePassword = releaseConfigValue("ANDROID_KEYSTORE_PASSWORD", "KEYSTORE_PASSWORD", "storePassword")
val releaseKeyAlias = releaseConfigValue("ANDROID_KEY_ALIAS", "KEY_ALIAS", "keyAlias")
val releaseKeyPassword = releaseConfigValue("ANDROID_KEY_PASSWORD", "KEY_PASSWORD", "keyPassword")

val hasReleaseSigning =
    releaseStorePath != null &&
        File(releaseStorePath).exists() &&
        releaseStorePassword != null &&
        releaseKeyAlias != null &&
        releaseKeyPassword != null

android {
    namespace = "dev.kinetic.athletic_performance"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "dev.kinetic.athletic_performance"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Required for Android 15/16 (16 KB memory page-size) uncompressed aligned JNI libs
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = File(releaseStorePath!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
