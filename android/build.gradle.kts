allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// TÜM EKLENTİLERİN COMPILE SDK SÜRGÜNÜNÜ ZORLA 36 YAPAR (AGP 9.0 API DSL)
subprojects {
    val configureSdk = {
        val androidExt = extensions.findByName("android")
        if (androidExt != null) {
            if (androidExt is com.android.build.api.dsl.LibraryExtension) {
                androidExt.compileSdk = 36
            } else if (androidExt is com.android.build.api.dsl.ApplicationExtension) {
                androidExt.compileSdk = 36
            }
        }
    }
    if (state.executed) {
        configureSdk()
    } else {
        afterEvaluate {
            configureSdk()
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}