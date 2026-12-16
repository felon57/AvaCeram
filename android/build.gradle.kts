
import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.file.Directory


allprojects {
    // Repositories for subproject buildscript dependencies
    buildscript {
        repositories {
            // Iranian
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

            // Chinese
            maven {
                url = uri("https://maven.aliyun.com/repository/google")
            }
            maven {
                url = uri("https://maven.aliyun.com/repository/public")
            }
            maven {
                url = uri("https://maven.aliyun.com/repository/gradle-plugin")
            }

            // Official fallback
            google()
            mavenCentral()
        }
    }

    // Repositories for normal dependencies
    repositories {
        maven {
            url = uri("https://mirror-maven.runflare.com/android/maven2/")
        }
        maven {
            url = uri("https://mirror-maven.runflare.com/maven2/")
        }
        maven {
            url = uri("https://maven.myket.ir")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/google")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/public")
        }
        google()
        mavenCentral()
    }
}




val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory.value(
        newSubprojectBuildDir
    )
}

subprojects {
    afterEvaluate {
        if (name == "jni_flutter" || name == "jni") {
            extensions.configure<LibraryExtension> {
                compileSdk = 36
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
