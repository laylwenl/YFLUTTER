allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }  // 添加JitPack仓库（用于RTMP库）
    }
    
    // 强制所有子项目使用 Java 21
    tasks.withType<JavaCompile> {
        sourceCompatibility = JavaVersion.VERSION_21.toString()
        targetCompatibility = JavaVersion.VERSION_21.toString()
        options.compilerArgs.add("-Xlint:-options")
    }
}

// 为缺少 namespace 的旧插件添加默认 namespace
subprojects {
    afterEvaluate {
        if (project.hasProperty("android")) {
            val android = project.extensions.findByName("android")
            if (android != null) {
                try {
                    val androidExt = android as com.android.build.gradle.BaseExtension
                    if (androidExt.namespace == null) {
                        // 为旧插件设置默认 namespace
                        androidExt.namespace = "com.${project.name.replace("-", "_")}"
                    }
                } catch (e: Exception) {
                    // 忽略错误
                }
            }
        }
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
