load("@bazel_skylib//lib:paths.bzl", "paths")

_LBL_ARCH_LUT = {
    Label("@platforms//cpu:x86_64"): "x86_64",
    Label("@platforms//cpu:aarch64"): "aarch64",
}

_ARCH_LBL_LUT = {v: k for k, v in _LBL_ARCH_LUT.items()}

def label_to_qemu_arch(arch):
    """Converts Bazel label to appropriate qemu architecture string

    Args:
        arch: Label | String

    Returns:
        string
    """
    if arch in _LBL_ARCH_LUT:
        return _LBL_ARCH_LUT[arch]
    else:
        fail("Can't convert architecture: {}".format(arch))

# Converts a target label to a path (make public?)
def resolve_target_path(path):
    if path.is_directory:
        return paths.join(path.short_path, path.basename)
    else:
        return path.short_path

def resolve_qemu_path(qemu, cpu, mode = "system"):
    """Get the path to the qemu binary

    Args:
        qemu: QemuToolchainInfo
        cpu: PlatformLabel
        mode: "system" | "user"

    Returns:
        path
    """
    if mode == "system":
        if cpu in qemu.systems:
            system = qemu.systems[cpu]
            return resolve_target_path(system.target) if system.target else system.path
        else:
            fail("Couldn't detect qemu for cpu: {}".format(cpu))
    elif mode == "user":
        fail("User mode emulation not implemented yet")
    else:
        fail("Invalid mode, must be 'system' or 'user'")

def dedent(text):
    lines = text.split("\n")

    # Find the minimum indentation level
    indent_level = min([len(line) - len(line.lstrip(" ")) for line in lines if line.strip()])
    return "\n".join([line[indent_level:] if line.strip() else "" for line in lines if line.strip()])
