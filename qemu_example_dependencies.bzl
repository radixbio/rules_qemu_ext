load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_file")

def _qemu_example_vms_impl(module_ctx):
    http_file(
        name = "ubuntu2404_x64",
        sha256 = "c3514bf0056180d09376462a7a1b4f213c1d6e8ea67fae5c25099c6fd3d8274b",
        urls = ["https://releases.ubuntu.com/24.04/ubuntu-24.04.3-live-server-amd64.iso"],
    )

qemu_example_vms = module_extension(
    implementation = _qemu_example_vms_impl,
)
