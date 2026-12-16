
pluginManagement {
    repositories {
        // Iranian mirrors
        maven {
            url = uri("https://mirror-maven.runflare.com/android/maven2/")
        }
        maven {
            url = uri("https://mirror-maven.runflare.com/gradle-plugins/")
        }
        maven {
            url = uri("https://mirror-maven.runflare.com/maven2/")
        }
        maven {
            url = uri("https://maven.myket.ir")
        }

        // Chinese mirrors - Aliyun
        maven {
            url = uri("https://maven.aliyun.com/repository/google")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/gradle-plugin")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/public")
        }

        // Official fallback
        google()
        mavenCentral()
        gradlePluginPortal()
    }

    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use {
                properties.load(it)
            }
            val path = properties.getProperty("flutter.sdk")
            require(path != null) {
                "flutter.sdk not set in local.properties"
            }
            path
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
