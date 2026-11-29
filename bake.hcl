variable "VERSION" {
    default = "2026.08.22"
}

target "_common" {
    context    = "."
    dockerfile = "docker/app.dockerfile"
    target   = "dev"
}

target "_common_agent" {
    context    = "."
    dockerfile = "docker/agent.dockerfile"
}

target "local" {
    inherits = ["_common"]
    tags     = [
        "iut-student-workspace:latest",
    ]
}

target "local_agent" {
    inherits = ["_common_agent"]
    tags     = [
        "iut-student-workspace:agent-latest",
    ]
}

target "release" {
    inherits = ["_common"]
    args = {
        APP_VERSION = "${VERSION}"
    }
    platforms = ["linux/amd64", "linux/arm64"]
    tags     = [
        "donovanbroquin/iut-student-workspace:latest",
        "donovanbroquin/iut-student-workspace:${VERSION}"
    ]
}

target "agent" {
    inherits = ["_common_agent"]
    args = {
        APP_VERSION = "${VERSION}"
    }
    platforms = ["linux/amd64", "linux/arm64"]
    tags     = [
        "donovanbroquin/iut-student-workspace:agent-latest",
        "donovanbroquin/iut-student-workspace:agent-${VERSION}"
    ]
}
