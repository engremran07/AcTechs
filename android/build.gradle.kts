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
    // Keep cached Pub plugins on the same drive as their source trees. Gradle
    // 8.14 rejects unit-test source collections whose base/output roots differ.
    val subprojectBuildDir = if (project.path == ":app") {
        newBuildDir.dir(project.name)
    } else {
        project.layout.projectDirectory.dir("build")
    }
    project.layout.buildDirectory.set(subprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
