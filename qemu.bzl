load("@com_github_rules_qemu//accelerator:utils.bzl", "label_to_qemu_accel")
load(":utils.bzl", "resolve_qemu_path", "resolve_target_path")

def _qemu_system_impl(ctx):
    toolchain = ctx.toolchains["@com_github_rules_qemu//toolchain:toolchain_type"].info

    qemu = resolve_qemu_path(toolchain, ctx.attr.platform_cpu)

    accelerator = ":".join([
        label_to_qemu_accel(x.label)
        for x in ctx.attr.accelerators +
                 toolchain.systems[ctx.attr.platform_cpu].accelerators
    ])

    display = "" if ctx.attr.display else "-display none"

    # Probably doing this wrong:
    image = resolve_target_path(ctx.attr.image.files.to_list()[0])

    port_forwards = ""
    if ctx.attr.port_forwards:
        port_forwards = ",".join([
            "hostfwd=tcp::{}-:{}".format(host, vm)
            for (host, vm) in ctx.attr.port_forwards.items()
        ])
    if port_forwards:
        port_forwards = "-net user," + port_forwards

    ctx.actions.write(
        output = ctx.outputs.executable,
        is_executable = True,
        content = """
            #!/usr/bin/env sh
            DIR=`mktemp -d`
            IMAGE=`basename {image}`
            cp {image} $DIR
            chmod +w  $DIR/$IMAGE
            {command} -hda $DIR/$IMAGE \\
                -machine accel={accelerator} \\
                -net nic {port_forwards} \\
                {display} -m {memory} \\
                {extra_args}
            """.format(
            command = qemu,
            memory = ctx.attr.memory,
            accelerator = accelerator,
            image = image,
            display = display,
            port_forwards = port_forwards,
            extra_args = ctx.attr.extra_qemu_args,
        ),
    )
    return [DefaultInfo(
        executable = ctx.outputs.executable,
        runfiles = ctx.runfiles(ctx.attr.image.files.to_list()),
    )]

qemu_system = rule(
    implementation = _qemu_system_impl,
    toolchains = ["@com_github_rules_qemu//toolchain:toolchain_type"],
    executable = True,
    attrs = {
        "extra_qemu_args": attr.string(
            default = "",
        ),
        "platform_cpu": attr.label(
            default = "@platforms//cpu:x86_64",
        ),
        "accelerators": attr.label_list(
            default = [],
        ),
        "memory": attr.string(
            default = "2048",
        ),
        "memory_slots": attr.string(
            default = "1",
        ),
        "memory_maximum": attr.string(
            default = "",  # TODO, default should be current value of `memory`
        ),
        "image": attr.label(
            allow_single_file = True,
            mandatory = True,
        ),
        "port_forwards": attr.string_dict(
            default = {},
        ),
        "cdrom": attr.label(
            allow_single_file = True,
        ),
        "floppy": attr.label(
            allow_single_file = True,
        ),
        "display": attr.bool(
            default = True,
        ),
    },
)
