plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.arx.storagepoc"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        applicationId = "com.example.arx.storagepoc"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Flutter 3.35 sets ABI filters on build types. Match the PoC's ARM64 device
    // so the APK cannot advertise an architecture missing the Flutter engine.
    buildTypes.configureEach {
        ndk.abiFilters.clear()
        ndk.abiFilters.add("arm64-v8a")
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("net.zetetic:sqlcipher-android:4.22.0") {
        version { strictly("4.22.0") }
    }
    implementation("androidx.sqlite:sqlite:2.7.0") {
        version { strictly("2.7.0") }
    }
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.2.10") {
        version { strictly("2.2.10") }
    }
}
