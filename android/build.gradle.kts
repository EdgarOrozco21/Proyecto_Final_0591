allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    // Plugin de Google Services (Firebase)
    id("com.google.gms.google-services") version "4.4.4" apply false
}

// Configuración de directorios (Flutter)
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// Tarea clean
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}