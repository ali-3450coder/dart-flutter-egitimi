plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.signing_lab"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Yerel eğitim uygulamasının kimliği; mağaza yayını kapsam dışıdır.
        applicationId = "com.example.signing_lab"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val labStore = System.getenv("F17M06_LAB_STORE")
    val labPassword = System.getenv("F17M06_LAB_PASSWORD")
    check((labStore == null) == (labPassword == null)) {
        "Laboratuvar imzası için anahtar deposu ve parola birlikte verilir."
    }
    if (labStore != null && labPassword != null) {
        val labRelease = signingConfigs.create("labRelease") {
            storeFile = file(labStore)
            storeType = "PKCS12"
            storePassword = labPassword
            keyAlias = "lab-release"
            keyPassword = labPassword
        }
        buildTypes.getByName("release").signingConfig = labRelease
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

