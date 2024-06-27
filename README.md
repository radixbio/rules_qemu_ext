# rules_qemu

This library provides Bazel bindings for QEMU. It is NOT hermetically sealed,
you must therefore provide your own QEMU installation. It has many of the same
limitations that the now deprecated `rules_docker` package contains. Finally, this library uses the older `WORKSPACE` file format, rather than the newer `MODULE` format.
 
## Installation

### Download

First, download QEMU. This can be done by going to the QEMU webpage or using
your system's package manager.

Then, in your workspace file, use `http_archive` to install the package, note that you will also need to install `skylib`. It is also important that you import it as the package name `@com_github_rules_packer`:

```python
load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

http_archive(
    name = "bazel_skylib",
    sha256 = "cd55a062e763b9349921f0f5db8c3933288dc8ba4f76dd9416aac68acee3cb94",
    urls = [
        "https://mirror.bazel.build/github.com/bazelbuild/bazel-skylib/releases/download/1.5.0/bazel-skylib-1.5.0.tar.gz",
        "https://github.com/bazelbuild/bazel-skylib/releases/download/1.5.0/bazel-skylib-1.5.0.tar.gz",
    ],
)

http_archive(name = "com_github_rules_packer", ...TODO...)
```

### Configuration

The toolchain needs to know the types of qemu architectures you plan on running
ahead of time. Use systems in the `@platforms//cpu` repository to specify the
desired systems.

```python
load("@com_github_rules_qemu//toolchain:qemu_toolchain.bzl", qemu_toolchain_configure = "toolchain_configure")

qemu_toolchain_configure(
    name = "qemu_config",
    required_systems = [
        "@platforms//cpu:x86_64",
        "@platforms//cpu:aarch64",
    ],
)

register_toolchains(
    "@com_github_rules_qemu//toolchain:default_windows_toolchain",
    "@com_github_rules_qemu//toolchain:default_osx_toolchain",
    "@com_github_rules_qemu//toolchain:default_linux_toolchain",
)
```

## Usage

This package can be used in a number of ways. The simplest way is the
`qemu_system` rule that directly runs a system image. Note that this happens
during run time NOT build time. Second, you can also invoke QEMU manually, or
pass it to other tools manually, using `resolve_qemu_path`. Its important to
also register a QEMU toolchain with any rule using this function.

### QEMU rules

The easiest way to use `rules_qemu` is with the `qemu_system` rule. For example,
to build an ubuntu image, you could put the following in your `BUILD` file:

```python
load("@com_github_rules_qemu//:qemu.bzl", "qemu_system")

qemu_system(
    name = "ubuntu",
    image = "@ubuntu2404_x64//file",
    platform_cpu = "@platforms//cpu:x86_64",
)
```

where `@ubuntu2404_x64//file` refers to an ubuntu iso defined in your
`WORKSPACE` file:

```python
http_file(
    name = "ubuntu2404_x64",
    sha256 = "8762f7e74e4d64d72fceb5f70682e6b069932deedb4949c6975d0f0fe0a91be3",
    urls = ["https://releases.ubuntu.com/24.04/ubuntu-24.04-live-server-amd64.iso"],
)
```

### Tollchains and `resolve_qemu_path`

First, any rule using a QEMU toolchain should register a toolchain of the form
`com_github_rules_qemu//toolchain:toolchain_type`. For example:

```python
new_rule = rule(
    toolchains = ["@com_github_rules_qemu//toolchain:toolchain_type"]
    ...
)
```

Now that rules can get a fully resolved QEMU path using
`resolve_qemu_path(qemu_toolchain, cpu_label)`. An example usage:

```python
load("@com_github_rules_qemu//utils.bzl", "resolve_qemu_path")

def my_rule_impl(ctx):
    ...
    qemu = resolve_qemu_path(
        ctx.toolchains["@com_github_rules_qemu//toolchain:toolchain_type"].info,
        "@platforms//cpus:x86_64"
    )
    ...
```

## Repository Structure

The following is a roadmap of the repository structure:

* `example`: Show an example use of `rules_qemu`.
* `WORKSPACE`: A complete workspace file for this directory. You will need to
  copy (and possibly modify) it to your own `WORKSAPCE` file.
* `accelerators/BUILD`: Where the possible hardware accelerators (e.g. kvm, tcg,
  etc.) for qemu are.
* `qemu.bzl`: The location of the `qemu_system` rules.
* `toolchain`: A meta-repository that finds the system QEMU and sets up a
  toolchain surrounding it.
* `utils.bzl`: Helper utilities, mostly used internally, but `resolve_qemu_path`
  is public.