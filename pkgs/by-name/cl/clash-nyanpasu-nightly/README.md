# clash-nyanpasu-nightly

> English · [中文（简体）](README_zh_CN.md)

This package builds the Linux nightly for `x86_64-linux` and `aarch64-linux` from the commit tagged [`pre-release`](https://github.com/libnyanpasu/clash-nyanpasu/releases/tag/pre-release). The updater resolves the tag once and pins the full commit and dependency hashes. Evaluation does not follow a branch or query GitHub.

Current version: 2.1.1-alpha.20270101153341.gd25cb3d.

## Usage

```bash
nix build .#clash-nyanpasu-nightly
./result/bin/clash-nyanpasu
```

The nightly and [stable package](../clash-nyanpasu/README.md) share executable names and user directories. Do not install both in the same profile. Quit the client and back up your configuration before switching. The nightly enables the upstream `nightly` feature but still uses Nixpkgs cores by default. Switching clients does not upgrade ClashRS or guarantee compatibility with Mihomo DNS syntax.

The package includes `nyanpasu-cli`, Bash, Fish and Zsh completions, and the matching agent skill. The CLI is available on `PATH` when you install the package in your profile. You can check both entries on the Integrations page without starting the desktop client:

```bash
./result/bin/nyanpasu-cli --json install --check
./result/bin/nyanpasu-cli --json skill status
```

With the existing [NixOS module](../clash-nyanpasu/README.md#nixos-module), set `package` to switch both the desktop client and the helper used by the service. The `withMihomo` and `withClashRs` options work as in the stable package.

```nix
programs.clash-nyanpasu = {
  enable = true;
  package = inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.clash-nyanpasu-nightly;
};
```

## Updating

```bash
./update.sh
./update.sh --force
```

Run `./update.sh` in this directory. The script resolves the `pre-release` tag and derives the Linux version from the UTC commit time and short hash. It skips unchanged revisions unless you pass `--force` to refresh the hashes. The repository batch updater also runs this script.

The updater downloads the source, pnpm dependencies and both sets of Cargo dependencies. This uses network bandwidth and disk space but does not compile the client or service. It writes the package definition and both READMEs only after obtaining all four hashes. A successful update does not verify compilation. Once the reviewed build definitions reach `main`, the [cache workflow](../../../../README.md#binary-cache) builds and publishes each architecture independently.
