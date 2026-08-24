allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://github.com/ArmKhan/ffmpeg-kit-maven/raw/main/repository") }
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

// Align Java/Kotlin JVM targets for all plugins (fixes flutter_facebook_auth 1.8 vs 17).
// Do NOT use afterEvaluate here — evaluationDependsOn(":app") already evaluates projects.
subprojects {
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = JavaVersion.VERSION_17.toString()
        targetCompatibility = JavaVersion.VERSION_17.toString()
    }
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinJvmCompile>().configureEach {
        compilerOptions {
            jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
        }
    }

    fun configureAndroidCompileOptions(androidExt: Any) {
        try {
            val compileOptions = androidExt.javaClass.getMethod("getCompileOptions").invoke(androidExt)
            compileOptions.javaClass
                .getMethod("setSourceCompatibility", JavaVersion::class.java)
                .invoke(compileOptions, JavaVersion.VERSION_17)
            compileOptions.javaClass
                .getMethod("setTargetCompatibility", JavaVersion::class.java)
                .invoke(compileOptions, JavaVersion.VERSION_17)
        } catch (_: Exception) {
            // ignore
        }
    }

    plugins.withId("com.android.library") {
        extensions.findByName("android")?.let(::configureAndroidCompileOptions)
    }
    plugins.withId("com.android.application") {
        extensions.findByName("android")?.let(::configureAndroidCompileOptions)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// FIX START (SAFE - NO afterEvaluate)
subprojects {

    plugins.withId("com.android.library") {
        extensions.findByName("android")?.let { androidExt ->
            try {
                val namespaceField = androidExt.javaClass.getMethod("getNamespace")
                val currentNamespace = namespaceField.invoke(androidExt)

                if (currentNamespace == null) {
                    val setNamespace =
                        androidExt.javaClass.getMethod("setNamespace", String::class.java)
                    setNamespace.invoke(androidExt, project.group.toString())
                }
            } catch (e: Exception) {
                // ignore
            }
        }
    }

    plugins.withId("com.android.application") {
        extensions.findByName("android")?.let { androidExt ->
            try {
                val namespaceField = androidExt.javaClass.getMethod("getNamespace")
                val currentNamespace = namespaceField.invoke(androidExt)

                if (currentNamespace == null) {
                    val setNamespace =
                        androidExt.javaClass.getMethod("setNamespace", String::class.java)
                    setNamespace.invoke(androidExt, project.group.toString())
                }
            } catch (e: Exception) {
                // ignore
            }
        }
    }
}
