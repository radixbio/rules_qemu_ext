local_repository(
    name = "com_github_rules_qemu",
    path = "."
)

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive", "http_file")

http_archive(
    name = "bazel_skylib",
    sha256 = "cd55a062e763b9349921f0f5db8c3933288dc8ba4f76dd9416aac68acee3cb94",
    urls = [
        "https://mirror.bazel.build/github.com/bazelbuild/bazel-skylib/releases/download/1.5.0/bazel-skylib-1.5.0.tar.gz",
        "https://github.com/bazelbuild/bazel-skylib/releases/download/1.5.0/bazel-skylib-1.5.0.tar.gz",
    ],
)

load("//toolchain:qemu_toolchain.bzl", "toolchain_configure")

toolchain_configure(
    name = "qemu_config",
    required_systems = ["@platforms//cpu:x86_64"],
)

register_toolchains(
    "//toolchain:default_windows_toolchain",
    "//toolchain:default_osx_toolchain",
    "//toolchain:default_linux_toolchain")

http_file(
    name = "ubuntu2404_x64",
    sha256 = "8762f7e74e4d64d72fceb5f70682e6b069932deedb4949c6975d0f0fe0a91be3",
    urls = ["https://releases.ubuntu.com/24.04/ubuntu-24.04-live-server-amd64.iso"],
)