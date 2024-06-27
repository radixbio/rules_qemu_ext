load("@bazel_skylib//:bzl_library.bzl", "bzl_library")
load(":qemu_toolchain.bzl", "qemu_toolchain")

package(default_visibility = ["//visibility:private"])

bzl_library(
    name = "qemu",
    srcs = ["qemu_toolchain.bzl"],
    visibility = ["//visibility:public"],
)

toolchain_type(
    name = "toolchain_type",
    visibility = ["//visibility:public"],
)

qemu_toolchain(
    name = "default_toolchain_impl",
    visibility = ["//visibility:public"],
)

toolchain(
    name = "default_linux_toolchain",
    target_compatible_with = [
        "@platforms//os:linux",
    ],
    #toolchain = ":default_toolchain_impl",
    toolchain = "@qemu_config//:toolchain",
    #toolchain_type = ":toolchain_type",
    toolchain_type = "@com_github_rules_qemu//toolchain:toolchain_type",
)

toolchain(
    name = "default_windows_toolchain",
    target_compatible_with = [
        "@platforms//os:windows",
    ],
    #toolchain = ":default_toolchain_impl",
    toolchain = "@qemu_config//:toolchain",
    #toolchain_type = ":toolchain_type",
    toolchain_type = "@com_github_rules_qemu//toolchain:toolchain_type",
)

toolchain(
    name = "default_osx_toolchain",
    target_compatible_with = [
        "@platforms//os:osx",
    ],
    #toolchain = ":default_toolchain_impl",
    toolchain = "@qemu_config//:toolchain",
    #toolchain_type = ":toolchain_type",
    toolchain_type = "@com_github_rules_qemu//toolchain:toolchain_type",
)
