load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@build_bazel_rules_apple//apple:ios.bzl", "ios_unit_test")
load("@build_bazel_rules_apple//apple/testing/default_runner:ios_test_runner.bzl", "ios_test_runner")

swift_library(
    name = "GOATGRAMUI",
    module_name = "GOATGRAMUI",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/AccountContext",
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
        "//submodules/ItemListUI",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramPresentationData",
        "//submodules/PresentationDataUtils",
        "//submodules/TelegramCore",
    ],
    visibility = [
        "//visibility:public",
    ],
)

ios_test_runner(
    name = "GOATGRAMUITestRunner",
    device_type = "iPhone 17",
    os_version = "26.5",
)

swift_library(
    name = "GOATGRAMUITestsLib",
    testonly = True,
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":GOATGRAMUI",
    ],
)

ios_unit_test(
    name = "GOATGRAMUITests",
    minimum_os_version = "15.0",
    runner = ":GOATGRAMUITestRunner",
    deps = [
        ":GOATGRAMUITestsLib",
    ],
)
