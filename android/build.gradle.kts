allprojects {
    repositories {
        // 同上：优先阿里云镜像
        maven("https://maven.aliyun.com/repository/google")
        maven("https://maven.aliyun.com/repository/public")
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
// 有些插件把 compileSdk 写死成 34，本机没有 platform-34 又下不下来。
// 在插件应用时就把 compileSdk 压到 36（已安装），避免构建去 Google 拉 SDK。
subprojects {
    listOf("com.android.library", "com.android.application").forEach { pluginId ->
        plugins.withId(pluginId) {
            val ext = extensions.findByName("android") ?: return@withId
            try {
                ext.javaClass
                    .getMethod("compileSdkVersion", Int::class.javaPrimitiveType)
                    .invoke(ext, 36)
            } catch (_: Throwable) {
                // 不同 AGP 版本签名不同，失败就交给默认值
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
