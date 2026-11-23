import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile

plugins {
    id("org.jetbrains.kotlin.android") apply false
}

allprojects {
    repositories {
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
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Some Flutter plugins (e.g. tflite_flutter) set a Java target (like 11) without
// setting a matching Kotlin jvmTarget, so Kotlin defaults to the host JDK (e.g. 25)
// and Gradle fails with "Inconsistent JVM-target compatibility".
// This rule aligns each plugin's Kotlin jvmTarget to match its own Java target.
subprojects {
    // Only apply to third-party plugin subprojects; :app configures its own target.
    if (name != "app") {
        plugins.withId("org.jetbrains.kotlin.android") {
            tasks.withType<KotlinCompile>().configureEach {
                // Find the paired Java compile task (e.g. compileDebugKotlin -> compileDebugJavaWithJavac).
                val javaTaskName = name.replace("Kotlin", "JavaWithJavac")
                val rawTarget = (project.tasks.findByName(javaTaskName) as? JavaCompile)
                    ?.targetCompatibility
                    ?: "17"
                // JvmTarget.fromTarget expects "1.8" instead of "8" for Java 8 plugins.
                val normalizedTarget = if (rawTarget == "8") "1.8" else rawTarget
                compilerOptions {
                    jvmTarget.set(JvmTarget.fromTarget(normalizedTarget))
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
