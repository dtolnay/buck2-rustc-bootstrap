# It is strongly recommend to set the following in .buckconfig.local for faster
# runner startup time:
#
#     [remote_execution_properties]
#     dockerNetwork = off
#
_buckconfig_remote_execution_properties = {
    prop: read_config("remote_execution_properties", prop)
    for prop in ["dockerNetwork"]
    if read_config("remote_execution_properties", prop)
}

_re_client_engine_address = read_config("buck2_re_client", "engine_address")

def executor_config(configuration: ConfigurationInfo) -> CommandExecutorConfig:
    use_windows_path_separators = False
    remote_arch = "amd64"
    for value in configuration.constraints.values():
        if str(value.label) == "prelude//os/constraints:os[windows]":
            use_windows_path_separators = True
        if str(value.label) == "prelude//cpu/constraints:cpu[arm64]":
            remote_arch = "arm64"

    if _re_client_engine_address:
        return CommandExecutorConfig(
            local_enabled = True,
            remote_enabled = True,
            use_limited_hybrid = True,
            remote_execution_properties = _buckconfig_remote_execution_properties | {
                "OSFamily": "Linux",
                "Arch": remote_arch,
                "container-image": "docker://docker.io/dtolnay/buck2-rustc-bootstrap:latest",
            },
            remote_execution_use_case = "buck2-rustc-bootstrap",
            use_windows_path_separators = use_windows_path_separators,
        )
    else:
        return CommandExecutorConfig(
            local_enabled = True,
            remote_enabled = False,
            use_windows_path_separators = use_windows_path_separators,
        )
