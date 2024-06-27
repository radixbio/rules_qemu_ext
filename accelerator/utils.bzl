"""Util Functions, used mostly for BUILD"""

# NOTE these accelerators are listed in priority order
_accelerators = ["kvm", "hvf", "nvmm", "xen", "whpx", "tcg"]

def qemu_to_label_accel(accel):
    return Label("@com_github_rules_qemu//accelerator:{}".format(accel))

def label_to_qemu_accel(accel):
    known = {
        Label("@com_github_rules_qemu//accelerator:{}".format(k)): k
        for k in _accelerators
    }

    if accel in known:
        return known[accel]
    elif Label(accel) in known:
        return known[Label(accel)]
    else:
        fail("Can't find accelerator: {}".format(accel))

def common_accelerators():
    return _accelerators

def config_common_accelerators(name = ""):
    """ Adds constrants for common accelerators """
    for i in _accelerators:
        native.constraint_value(
            name = i,
            constraint_setting = ":accelerator",
            visibility = ["//visibility:public"],
        )
