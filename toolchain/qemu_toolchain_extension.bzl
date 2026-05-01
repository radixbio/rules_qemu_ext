load("//toolchain:qemu_toolchain.bzl", "toolchain_configure")

config = tag_class(
    attrs = {
        "name": attr.string(),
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
)

def _qemu_config_impl(module_ctx):
    for mod in module_ctx.modules:
        if not mod.is_root:
            continue
        for config_tag in mod.tags.config:
            toolchain_configure(
                name = config_tag.name,
                required_systems = config_tag.required_systems,
                system_paths = config_tag.system_paths,
                system_targets = config_tag.system_targets,
                img_path = config_tag.img_path,
                img_target = config_tag.img_target,
            )

qemu_config_extension = module_extension(
    implementation = _qemu_config_impl,
    tag_classes = {"config": config},
)
