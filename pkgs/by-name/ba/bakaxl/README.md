# BakaXL

> English · [简体中文](README_zh_CN.md)

[BakaXL](https://github.com/BakaXL-Launcher/BakaXL) is a Minecraft launcher. This package repacks the official [Linux release](https://github.com/BakaXL-Launcher/BakaXL/releases/latest) and includes the upstream desktop entry, icons and Tauri GStreamer plugin.

Current version: 4.0.4.

## Usage

From the repository root:

```bash
nix run .#bakaxl
```

With the [flake input](../../../../README.md#usage), add `inputs.nix-packages.packages.x86_64-linux.bakaxl` to `environment.systemPackages`. Then run `bakaxl` or open BakaXL from the application menu.

## Requirements

- Only `x86_64-linux` is supported. Upstream provides neither a Linux ARM64 binary nor the launcher source needed to build one.
- The package is marked `unfree`. The flake allows unfree packages. If you import the repository with your own Nixpkgs instance, allow `bakaxl` and `bakaxl-unwrapped` there.

## Nix options

| Option | Default | Description |
| --- | --- | --- |
| `enableFHS` | `false` | Use the native Nix wrapper by default. Enable FHS support for downloaded Linux Java runtimes. |
| `webkitRenderDevice` | `null` | In either mode, set an absolute render device path for WebKit. The default preserves `WEBKIT_WEB_RENDER_DEVICE_FILE`. An explicit path overrides it without selecting the Minecraft GPU or disabling hardware acceleration. |
| `jdks` | `[ jdk25 jdk21 jdk17 jdk8 ]` | Bundle the same four JDKs as Prism Launcher in Nixpkgs. The first entry sets `java` and `JAVA_HOME` for the launcher, not the system. Instances can select a different version. |

Combine these options with `.override` in your NixOS configuration. Omit any options you want to leave at their defaults and replace the example GPU path with [your render node](#troubleshooting-hybrid-graphics).

```nix
environment.systemPackages = [
  (inputs.nix-packages.packages.x86_64-linux.bakaxl.override {
    enableFHS = true;
    webkitRenderDevice = "/dev/dri/by-path/pci-0000:00:02.0-render";
    jdks = [ pkgs.jdk25 pkgs.jdk21 ];
  })
];
```

> [!WARNING]
> `jdks` **replaces the entire default list**. It does not merge with it. If you omit a required version, an instance may have no compatible Java. `jdks = [ ];` bundles no Java and leaves the inherited Java environment unchanged. Supply a compatible runtime yourself. Use at most one JDK per major version.

### Java runtime paths

- `enableFHS = false;` (default): use a bundled or system Java provided by Nix. The wrapper adds the JDKs to `PATH`. If a version is not detected, select its `bin/java` under `share/bakaxl/jvm/java-<major>` in the package output. Standard Linux downloads may not run on NixOS.
- `enableFHS = true;`: Bubblewrap provides standard Linux paths for externally downloaded x86_64 Java runtimes and requires user namespaces. Bundled JDKs are available at `/usr/lib/jvm/java-<major>/bin/java` inside the launcher environment.

Neither mode disables BakaXL’s own download logic or rewrites existing instance settings.

## Troubleshooting hybrid graphics

If BakaXL shows a transparent window, reports Wayland `Error 71` or fails to create a GBM buffer, try selecting a different GPU for WebKit. First match the PCI address from `lspci` (provided by `pciutils`) to a render node on your machine:

```bash
lspci -nn | grep -Ei "VGA|3D controller|Display controller"
ls -l /dev/dri/by-path/*-render
```

For example, if the integrated GPU is at `00:02.0`, test it from the repository root. Replace the example path with your own. A PCI path is more stable than a numbered node such as `renderD128`.

```bash
WEBKIT_WEB_RENDER_DEVICE_FILE=/dev/dri/by-path/pci-0000:00:02.0-render nix run .#bakaxl
```

If the display works, use the tested path for `webkitRenderDevice` in the [Nix options](#nix-options) above.

## Updating

Run `./update.sh` in this directory for the latest stable release, or pass a version. The script needs `gh` authenticated with GitHub, `jq` and Nix. It checks the Linux DEB against the GitHub asset digest before updating the package and both READMEs. Review any change to an existing release before using `./update.sh --force VERSION`.
