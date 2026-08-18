buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // PLUGIN DO GOOGLE SERVICES
        classpath("com.google.gms:google-services:4.4.2")
        
        // --- MUDANÇA IMPORTANTE: Usando Kotlin 1.7.10 (Mais compatível) ---
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.7.10")
        
        // Plugin Android Tools (Necessário em alguns setups)
        classpath("com.android.tools.build:gradle:7.3.0")
    }
}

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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}