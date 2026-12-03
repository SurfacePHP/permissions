`bash build.sh /absolute/path/libsurface_plugin_permissions.dylib` builds the
v1 ABI on macOS 11+; optionally set `SURFACE_MACOS_ARCH`.

`status` queries camera, microphone and location authorization using native
frameworks. Android permission identifiers for these are accepted as aliases.
`shouldShowRationale` is false because macOS has no corresponding API.
`request` succeeds if already granted; otherwise it explicitly fails until the
host supports asynchronous authorization prompts.
