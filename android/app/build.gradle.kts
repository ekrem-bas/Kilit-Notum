import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ekrembas.KilitNotum"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ekrembas.KilitNotum"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val keystoreProperties = Properties()
    val keystorePropertiesFile = rootProject.file("key.properties")
    val hasKeyPropertiesFile = keystorePropertiesFile.exists()
    if (hasKeyPropertiesFile) {
        FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
    }

    val envStoreFile = System.getenv("KEYSTORE_FILE")
    val envStorePassword = System.getenv("KEYSTORE_PASSWORD")
    val envKeyAlias = System.getenv("KEY_ALIAS")
    val envKeyPassword = System.getenv("KEY_PASSWORD")
    val hasEnvSigning = !envStoreFile.isNullOrBlank() &&
        !envStorePassword.isNullOrBlank() &&
        !envKeyAlias.isNullOrBlank() &&
        !envKeyPassword.isNullOrBlank()

    val hasReleaseKeystore = hasEnvSigning || hasKeyPropertiesFile

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                if (hasEnvSigning) {
                    keyAlias = envKeyAlias
                    keyPassword = envKeyPassword
                    storePassword = envStorePassword
                    val candidate = file(envStoreFile)
                    storeFile = if (candidate.exists()) candidate else rootProject.file(envStoreFile)
                } else {
                    keyAlias = keystoreProperties.getProperty("keyAlias")
                    keyPassword = keystoreProperties.getProperty("keyPassword")
                    val storeFilePath = keystoreProperties.getProperty("storeFile")
                    storeFile = if (storeFilePath != null) {
                        val candidate = file(storeFilePath)
                        if (candidate.exists()) candidate else rootProject.file(storeFilePath)
                    } else {
                        null
                    }
                    storePassword = keystoreProperties.getProperty("storePassword")
                }
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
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
