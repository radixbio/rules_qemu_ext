"""
This BUILD file is auto-generated from toolchain/BUILD.tpl
"""
package(default_visibility = ["//visibility:public"])

load("@com_github_rules_qemu//toolchain:qemu_toolchain.bzl",
     "qemu_toolchain", "qemu_toolchain_system")

%{SYSTEMS}

qemu_toolchain(
    name = "toolchain",
    systems = [%{SYSTEM_LIST}],
    %{IMG_ATTR}
)
