load("@rules_qemu//:qemu.bzl", "qemu_system")
# load("@rules_qemu//toolchain:qemu_toolchain.bzl", "qemu_toolchain")

qemu_system(
    name = "ubuntu",
    image = "@ubuntu2404_x64//file",
    platform_cpu = "@platforms//cpu:x86_64",
)
