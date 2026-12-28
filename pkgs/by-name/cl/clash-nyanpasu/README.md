# clash-nyanpasu

> English · [中文（简体）](README_zh_CN.md)

[Clash Nyanpasu](https://nyanpasu.org/) is a desktop Clash client with profile management, proxy groups, connection inspection, and TUN support. This package builds the client and service from source for `x86_64-linux` and `aarch64-linux`.

Current version: 2.0.1.

## Contents

The package installs the desktop application, its `nyanpasu-service` helper, geodata resources, and symlinks to the Nixpkgs Mihomo and ClashRS cores by default. Meow is not available in Nixpkgs and is therefore not included. The build is offline after sources are fetched: network-only upstream proc-macro and translation-plugin assets are pinned and patched locally.

From the repository root:

```bash
nix build .#clash-nyanpasu
./result/bin/clash-nyanpasu
```

The Mihomo and ClashRS sidecars can be disabled through the package arguments `withMihomo` and `withClashRs`; the optional settings are mainly useful to downstream configurations that only need one core.

## NixOS module

Add this repository as the `nix-packages` flake input. In your `nixosSystem` call, include the [module](modules/nixos.nix) alongside your existing modules. For the desktop client alone, omit the `service` block.

```nix
modules = [
  inputs.nix-packages.nixosModules.clash-nyanpasu
  {
    programs.clash-nyanpasu = {
      enable = true;
      service = {
        enable = true;
        user = "alice"; # Replace with your trusted desktop user.
      };
    };
  }
];
```

**Only enable the service for a user you trust with root access.** The root service can run cores from the user's data directory. The module adds the selected user to the `nyanpasu` group, prepares the directories and owner binding, and starts `elaina-nyanpasu-service` at boot. Log out and back in after group membership changes.

Options under `programs.clash-nyanpasu`:

| Option | Default | Purpose |
| --- | --- | --- |
| `enable` | `false` | Install the desktop client. |
| `package` | This repository's package built with the host's `pkgs` | Supply a different package containing the client and `nyanpasu-service`. |
| `service.enable` | `false` | Enable the privileged service. Requires `enable = true`. |
| `service.user` | `null` | Required for the service. Select one non-root account declared with `isNormalUser = true`. |
| `service.configDir` | `null` | Desktop configuration directory, defaults to `~/.config/clash-nyanpasu`. |
| `service.dataDir` | `null` | Desktop data directory, defaults to `~/.local/share/clash-nyanpasu`. |
| `service.localIpcPolicy` | `"disable"` | Control the core over HTTP (`"disable"`), prefer a Unix socket with HTTP fallback (`"prefer"`), or require a Unix socket (`"force"`). |

Directory overrides only tell the service where to find the desktop client's files. If you customize `XDG_CONFIG_HOME` or `XDG_DATA_HOME`, set the corresponding absolute path including the `clash-nyanpasu` suffix.

Select service mode and TUN in the client as needed. Do not use the GUI service installer on NixOS: it writes to `/usr/bin` and `/etc/systemd/system`. The module does not change firewall settings, routing rules, or desktop preferences.

## Update

Run these commands from this package directory with GitHub CLI (`gh`), Python 3, and Nix available:

```bash
./update.sh                  # Latest release
./update.sh 2.0.1            # Specific release
./update.sh --force 2.0.1    # Refresh hashes even if the revision is unchanged
```

The script resolves the release tag to a commit and skips an unchanged release unless forced. It calculates the source, pnpm, and both Cargo hashes in a temporary copy. It updates the package files and both READMEs only after a successful build.
