load(
    "@com_github_rules_qemu//:utils.bzl",
    "dedent",
    "label_to_qemu_arch",
    "resolve_target_path",
)
load("@com_github_rules_qemu//accelerator:utils.bzl", "qemu_to_label_accel")

# =============================================================================

QemuSystemInfo = provider(
    doc = "Information for a specific binary in the toolchain",
    fields = {
        "path": "Path to the QEMU Executable",
        "target": "Target to the QEMU Executable",
        "architecture": "The CPU Architecture for this QEMU Executable",
        "accelerators": "List of supported accelerators",
    },
)

def _qemu_toolchain_system_impl(ctx):
    return [QemuSystemInfo(
        architecture = ctx.attr.architecture,
        path = ctx.attr.path,
        target = ctx.attr.target,
        accelerators = ctx.attr.accelerators,
    )]

qemu_toolchain_system = rule(
    implementation = _qemu_toolchain_system_impl,
    attrs = {
        "toolchain": attr.label(
            doc = "The toolchain to attach this system to",
        ),
        "path": attr.string(
            doc = "Path to QEMU binary",
        ),
        "target": attr.label(
            allow_files = True,
            executable = True,
            cfg = "exec",
            doc = "Bazel target for Qemu, don't use with `path`",
        ),
        "architecture": attr.label(
            doc = "The CPU architecture for this QEMU binary",
        ),
        "accelerators": attr.label_list(
            allow_empty = False,
            doc = "The accelerators this install supports",
        ),
    },
)

# =============================================================================

QemuToolchainInfo = provider(
    doc = "Qemu toolchain rule parameters",
    fields = {
        "systems": "SystemInfo for each specific binary",
        "img_path": "Path to qemu-img",
        "img_target": "Target for qemu-img",
    },
)

def _qemu_toolchain_impl(ctx):
    return [platform_common.ToolchainInfo(
        info = QemuToolchainInfo(
            systems = {s[QemuSystemInfo].architecture: s[QemuSystemInfo] for s in ctx.attr.systems},
            img_path = ctx.attr.img_path,
            img_target = ctx.attr.img_target,
        ),
    )]

qemu_toolchain = rule(
    implementation = _qemu_toolchain_impl,
    attrs = {
        "systems": attr.label_list(
            default = [],
        ),
        "img_path": attr.string(
            doc = "Path to qemu binary",
        ),
        "img_target": attr.label(
            allow_files = True,
            executable = True,
            cfg = "exec",
            doc = "Bazel target for Qemu, don't use with `tool_path`",
        ),
    },
)

# =============================================================================

def _list_accelerators(ctx, qemu_path):
    res = ctx.execute([qemu_path, "-accel", "help"], timeout = 5)
    if res.return_code == 0:
        accel = res.stdout.split("\n")[1:]
        return [qemu_to_label_accel(i) for i in reversed(accel) if i != ""]
    else:
        fail("Couldn't get supported accelerators for {}".format(qemu_path))

def _toolchain_configure_impl(repository_ctx):
    def _path_target_split(tool_target, tool_path, arch = False, tool_name = False, prefix = ""):
        qemu_arch = arch and label_to_qemu_arch(arch)

        def resolve_qemu():
            if tool_target and tool_path:
                fail("Can only use one of `tool_target` and `tool_path`")
            if tool_target:
                return {"type": "target", "value": tool_target}
            elif tool_path:
                return {"type": "path", "value": tool_path}
            else:
                qemu_name = tool_name or "qemu-system-{}".format(qemu_arch)
                qemu_path = repository_ctx.which(qemu_name)
                if qemu_path:
                    return {"type": "path", "value": qemu_path}
                else:
                    fail("Qemu not provided and could not be found")

        qemu = resolve_qemu()
        qemu_path = qemu["value"] if qemu["type"] == "path" else resolve_target_path(qemu)
        accel = _list_accelerators(repository_ctx, qemu_path) if prefix == "" else []
        accel_str = [str(a) for a in accel]

        def mk_attr_line():
            if tool_name and qemu_arch:
                fail("Internal Error: Can only use one of tool_name and arch")

            if qemu["type"] == "target":
                return "{}target = \"{}\",".format(prefix, qemu["value"])
            else:
                return "{}path = \"{}\",".format(prefix, qemu["value"])

        attr_line = mk_attr_line()
        if prefix == "":
            return qemu | {
                "arch": arch,
                "name": "system_{}".format(qemu_arch),
                "config": dedent("""
                    qemu_toolchain_system(
                        name = "system_{qemu_arch}",
                        accelerators = {accel},
                        architecture = "{arch}",
                        {attr_line}
                    )""".format(
                    qemu_arch = qemu_arch,
                    arch = arch,
                    attr_line = attr_line,
                    accel = accel_str,
                )),
            }
        else:
            return qemu | {"config": attr_line}

    systems = [
        _path_target_split(
            repository_ctx.attr.system_targets.get(system),
            repository_ctx.attr.system_paths.get(system),
            arch = system,
        )
        for system in repository_ctx.attr.required_systems
    ]

    repository_ctx.template(
        "BUILD",
        Label("@com_github_rules_qemu//toolchain:BUILD.tpl"),
        {
            "%{SYSTEMS}": "\n".join([i["config"] for i in systems]),
            "%{SYSTEM_LIST}": ",".join(["\":{}\"".format(i["name"]) for i in systems]),
            "%{IMG_ATTR}": _path_target_split(repository_ctx.attr.img_target, repository_ctx.attr.img_path, tool_name = "qemu-img", prefix = "img_")["config"],
        },
        False,
    )

toolchain_configure = repository_rule(
    implementation = _toolchain_configure_impl,
    attrs = {
        "required_systems": attr.label_list(
            doc = "List of systems to resolve from host environment",
        ),
        "system_paths": attr.label_keyed_string_dict(
            doc = "Paths to QEMU systems, can't conflict with system_targets",
        ),
        "system_targets": attr.label_keyed_string_dict(
            doc = "Targets to QEMU systems, can't conflict with system_paths",
        ),
        "img_path": attr.string(
            mandatory = False,
            doc = "TODO",
        ),
        "img_target": attr.string(
            mandatory = False,
            doc = "TODO",
        ),
    },
    environ = [
        "PATH",
    ],
)
