# rules_qemu

Bazel bindings for QEMU. Not hermetically sealed — you must provide your own QEMU installation on the host.

## Installation

### Prerequisites

Install QEMU via your system package manager or the [QEMU website](https://www.qemu.org/download/).

### MODULE.bazel

```python
bazel_dep(name = "rules_qemu", version = "0.2.0")
archive_override(
    module_name = "rules_qemu",
    integrity = "sha256-s5zdgEKE0mKVPWAdsvZblEy9d5QmXX8GJfY9+ZiWRhU=",
    strip_prefix = "rules_qemu_ext-0.2.0",
    urls = ["https://github.com/radixbio/rules_qemu_ext/archive/refs/tags/v0.2.0.tar.gz"],
)

# Configure QEMU toolchain
qemu_config_ext = use_extension("@rules_qemu//toolchain:qemu_toolchain_extension.bzl", "qemu_config_extension")
qemu_config_ext.config(
    name = "qemu_config",
    required_systems = [
        "@platforms//cpu:x86_64",
        "@platforms//cpu:aarch64",
    ],
)
use_repo(qemu_config_ext, "qemu_config")

# Register QEMU toolchains
register_toolchains(
    "@rules_qemu//toolchain:default_windows_toolchain",
    "@rules_qemu//toolchain:default_osx_toolchain",
    "@rules_qemu//toolchain:default_linux_toolchain",
)

# Optional: load example VM images
qemu_example_dependencies_ext = use_extension("@rules_qemu//:qemu_example_dependencies.bzl", "qemu_example_vms")
use_repo(qemu_example_dependencies_ext, "ubuntu2404_x64")
```

## Usage

### `qemu_system` rule

Run a system image at build time:

```python
load("@rules_qemu//:qemu.bzl", "qemu_system")

qemu_system(
    name = "ubuntu",
    image = "@ubuntu2404_x64//file",
    platform_cpu = "@platforms//cpu:x86_64",
)
```

The image can be any `http_file` target pointing to an ISO, e.g.:

```python
# In MODULE.bazel, via the example dependencies extension shown above,
# or declared directly:
http_file(
    name = "ubuntu2404_x64",
    sha256 = "c3514bf0056180d09376462a7a1b4f213c1d6e8ea67fae5c25099c6fd3d8274b",
    urls = ["https://releases.ubuntu.com/24.04/ubuntu-24.04.3-live-server-amd64.iso"],
)
```

### `resolve_qemu_path`

For rules that need to invoke QEMU directly, register the toolchain and resolve the binary path:

```python
load("@rules_qemu//:utils.bzl", "resolve_qemu_path")

def my_rule_impl(ctx):
    qemu = resolve_qemu_path(
        ctx.toolchains["@rules_qemu//toolchain:toolchain_type"].info,
        "@platforms//cpu:x86_64",
    )
```

Any rule using this must declare `toolchains = ["@rules_qemu//toolchain:toolchain_type"]`.

## Repository Structure

- `example/` — example usage of `rules_qemu`
- `accelerators/BUILD` — available hardware accelerators (kvm, tcg, etc.)
- `qemu.bzl` — `qemu_system` rule
- `toolchain/` — finds system QEMU and sets up the toolchain
- `utils.bzl` — helpers; `resolve_qemu_path` is public API
