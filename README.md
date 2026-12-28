# nix-packages

> English · [简体中文](README_zh_CN.md)

Mooling0602's [NUR](https://github.com/nix-community/NUR) repository. May include other packages in the future.

## Usage

### Add flake inputs

```nix
{
  inputs.nix-packages.url = "github:Mooling0602/nix-packages";
  # ...
}
```

### With NUR Example

```nix
{ pkgs, ... }: {
  nixpkgs.overlays = [ (final: prev: {
    qoder-ide = (import (builtins.fetchTarball "https://github.com/Mooling0602/nix-packages/archive/main.tar.gz") { pkgs = final; }).qoder-ide;
  }) ];
}
```

## NixOS modules

The [Clash Nyanpasu module](pkgs/by-name/cl/clash-nyanpasu/README.md#nixos-module) is available as `inputs.nix-packages.nixosModules.clash-nyanpasu`. Both the desktop client and its privileged service are opt-in.

## Binary cache

The [NUR binary cache workflow](.github/workflows/cachix.yml) reads the [package list](.github/packages.json). To cache another registered package, add its name and supported `systems` there. Optionally list the `executables` to check under `bin`. No workflow edits are needed. Each package and system has an independent build and [Cachix pin](https://docs.cachix.org/pins). CI uploads only runtime closures to `mooling`, keeps the latest revision per pin and verifies the pin before reporting success.

On `main`, CI automatically builds and publishes packages whose list entry or top-level `*.nix` files under `pkgs/by-name/<prefix>/<name>/` changed. Unlisted packages, documentation, update scripts and nested modules do not start cache builds. CI skips pushes whose last commit starts with `ci(no-build):`, `ci(no-build)!:`, `docs` or `chore`, including scoped and breaking variants of the last two.

Set `CACHIX_AUTH_TOKEN` to a repository secret with push and pin permissions for `mooling`. To warm the cache, choose **Run workflow** on `main`. Set **package** to one listed name or leave it blank for all. A manual run only builds and estimates the compressed upload unless **publish** is checked.

CI reads the root Nixpkgs input from the [system lock file](https://github.com/Mooling0602/dms-starter/blob/refactor%21/flake.lock) without changing this repository's lock. Updates to the system repository alone do not trigger this workflow. If the system update is still local, run this in the system repository and paste the single JSON object into the manual `nixpkgs_lock` input or the Actions variable `NIXPKGS_LOCK` for pushes:

```bash
jq -c '.nodes as $n | $n[$n[.root].inputs.nixpkgs].locked' flake.lock
```

The manual input takes precedence over the variable. Remove the variable once the system lock is published to resume following it. Compare the store path in the job summary with `nix eval --raw .#nixosConfigurations.mooling-laptop.config.programs.clash-nyanpasu.package.outPath` in the system repository. Only identical paths can use the same cached build.

## Packages

| Package | Description |
| --- | --- |
| [`bakaxl`](pkgs/by-name/ba/bakaxl/README.md) | BakaXL, a Minecraft launcher repackaged from the official Linux `.deb` (unfree, x86_64-linux only) |
| [`clash-nyanpasu`](pkgs/by-name/cl/clash-nyanpasu/README.md) | Clash Nyanpasu 2, a desktop Clash client with profile management, bundled Mihomo/ClashRS cores, and TUN support, built from source (GPL-3.0-or-later, x86_64-linux and aarch64-linux) |
| [`clash-nyanpasu-nightly`](pkgs/by-name/cl/clash-nyanpasu-nightly/README.md) | Clash Nyanpasu nightly, built from the commit tagged `pre-release` (GPL-3.0-or-later, x86_64-linux and aarch64-linux) |
| [`clawd-on-desk`](pkgs/by-name/cl/clawd-on-desk/README.md) | Desktop companion pet that reacts to AI coding assistant sessions in real time (x86_64-linux only) |
| [`elyterminal`](pkgs/by-name/el/elyterminal/README.md) | GPU-rendered terminal built with GPUI and Ely, from the official `.deb` (MIT, x86_64-linux only) |
| [`niri-input-portal`](pkgs/by-name/ni/niri-input-portal/README.md) | xdg-desktop-portal InputCapture backend that lets Deskflow-style keyboard/mouse sharing software push this machine's input and clipboard to another computer under niri, built from source (MIT, Linux) |
| [`openfic`](pkgs/by-name/op/openfic/README.md) | OpenFic, an AI-native writing tool for fiction authors, from the official tar.gz release (Apache-2.0, x86_64-linux only) |
| [`pebble-mail`](pkgs/by-name/pe/pebble-mail/README.md) | Pebble, a local-first desktop email client built with Rust, Tauri, and React, from the official `.deb` (AGPL-3.0, x86_64-linux only) |
| [`qoder`](pkgs/by-name/qo/qoder/README.md) | Qoder, an agent workbench for human and AI software teams, from the official `.deb` (unfree, x86_64-linux only) |
| [`qoder-ide`](pkgs/by-name/qo/qoder-ide/README.md) | Qoder IDE, Agentic IDE for Real Software (unfree, x86_64-linux only) |
| [`startlive`](pkgs/by-name/st/startlive/README.md) | StartLive, start Bilibili live streams without the official LiveHime client, built from the GitHub release tag (GPL-3.0, Linux) |
| [`xiaomi-mimo-desktop`](pkgs/by-name/xi/xiaomi-mimo-desktop/README.md) | Xiaomi MiMo Desktop (小米 MiMo 桌面客户端), Xiaomi's official AI desktop agent, from the official Linux `.deb`, run in an FHS sandbox (unfree, x86_64-linux only) |

The `deepseek-harness`, `deepseek-harness-git`, and `deepseek-harness-desktop` packages have moved to [deepseek-harness-linux](https://github.com/Mooling0602/deepseek-harness-linux). Existing users should switch to that project.

## License

MIT
