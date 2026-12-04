import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase plugins only when the (git-ignored) config file is present, so
// clones without google-services.json keep building. Release builds on the
// owner's machine have the file → Crashlytics symbol upload works there.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

// Release signing is read from android/key.properties (git-ignored). When that
// file is absent (CI, fresh clones, this dev env) the build falls back to the
// debug keys so `flutter build`/`flutter run --release` still works.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseSigning = keystorePropertiesFile.exists()
if (hasReleaseSigning) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.thinkube.qubble"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs core library desugaring so its
        // java.time usage works down to the app's minSdk. Paired with the
        // desugar_jdk_libs dependency at the bottom of this file.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.thinkube.qubble"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Use the real upload key when key.properties is present, otherwise
            // fall back to debug keys so the project always builds.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // Optimize release builds with R8 and remove resources that are
            // unreachable after code shrinking.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

// A release artifact signed with the debug key is silently useless: the Play
// Console rejects the upload. The fallback above keeps `flutter run --release`
// working on a fresh clone, so the guard sits on the release ARTIFACT tasks
// only — debug and profile builds are untouched. Both values are read at
// configuration time so the check stays configuration-cache safe.
val allowDebugSigning = project.findProperty("qubble.allowDebugSigning") == "true"
tasks.matching { it.name == "bundleRelease" || it.name == "assembleRelease" }
    .configureEach {
        doFirst {
            if (!hasReleaseSigning && !allowDebugSigning) {
                throw GradleException(
                    "Release signing is not configured: android/key.properties " +
                        "is missing, so this artifact would be signed with the " +
                        "DEBUG key and rejected by the Play Console. Create it " +
                        "(see android/key.properties.example), or pass " +
                        "-Pqubble.allowDebugSigning=true for a throwaway build.",
                )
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

dependencies {
    // Enables core library desugaring (see compileOptions above) — required by
    // flutter_local_notifications' AAR metadata check.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Play Games Services v2: QubbleApplication initializes the SDK. Same
    // version the games_services plugin compiles against.
    implementation("com.google.android.gms:play-services-games-v2:21.0.0")
    // Play Install Referrer: MainActivity reads the referrer of the listing
    // link a new player installed from (a shared Daily, 1.9.0). Version as in
    // developer.android.com/google/play/installreferrer/library.
    implementation("com.android.installreferrer:installreferrer:2.2")
}
