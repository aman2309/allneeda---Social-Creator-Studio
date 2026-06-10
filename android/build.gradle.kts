//allprojects {
//    repositories {
//        google()
//        mavenCentral()
//        maven { url = uri("https://github.com/ArmKhan/ffmpeg-kit-maven/raw/main/repository") }
//    }
//}
//
//val newBuildDir: Directory =
//    rootProject.layout.buildDirectory
//        .dir("../../build")
//        .get()
//rootProject.layout.buildDirectory.value(newBuildDir)
//
//subprojects {
//    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
//    project.layout.buildDirectory.value(newSubprojectBuildDir)
//}
//subprojects {
//    project.evaluationDependsOn(":app")
//}
//
//tasks.register<Delete>("clean") {
//    delete(rootProject.layout.buildDirectory)
//}
//
//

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
