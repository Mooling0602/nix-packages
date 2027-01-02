# qoder-ide

> English · [中文（简体）](README_zh_CN.md)

[Qoder IDE](https://qoder.com/en/ide) — Agentic IDE for Real Software. It's a closed-source commercial
software (`unfree`), and currently only supported on `x86_64-linux`.

Upstream split Qoder into separate products: this package installs **Qoder IDE**
only. The standalone Qoder app is packaged separately as
[`qoder`](../qoder/README.md); the standalone `qoder` CLI is not included
either. The IDE's own CLI bridge is available as
`$out/share/qoder-ide/bin/qoder`.

## Maintenance notes

Current version: 1.47.1. When a newer version is available upstream, you may
wait for this package to be updated, or open an Issue to request it.

When upstream releases a new version, update the `version` and `hash` in
`package.nix`. The direct download URL is:

```text
https://download.qoder.com/release/<version>/qoder-ide_amd64.deb
```

Before 1.25.1 the IDE was published as `qoder_amd64.deb` under the same
`release/<version>/` path. That filename changed with the product rename and is
no longer published, also no longer supported by this packaging repository; the old `release/latest/qoder_amd64.deb` URL still responds
but is frozen at the pre-rename 1.24.2 build.

To get the SRI-format hash:

```sh
nix store prefetch-file https://download.qoder.com/release/<version>/qoder-ide_amd64.deb

# or use nix-prefetch-url and convert
nix-prefetch-url https://download.qoder.com/release/<version>/qoder-ide_amd64.deb | xargs nix hash to-sri --type sha256
```

Alternatively, run the update script. With no arguments it compares release entries in the [official Markdown changelog](https://changelog.qoder.com/zh/ide.md) with the Debian `control` metadata from `release/latest/qoder-ide_amd64.deb` and takes the newer version, since the `latest` download can lag behind.

If one source fails, the script reports the problem and uses the other. It stops if neither source yields a version or if the detected version is older than the packaged one. You can still specify a version manually:

```sh
./update.sh
./update.sh <version>
./update.sh -f <version>
```

If the target version matches the current version in `package.nix`, the script
exits without recomputing the hash. Using `-f` or `--force` requires a version
and forces the hash to be recomputed.

## References

This package is based on the unofficial packaging from
[boheastill/qoder-nix](https://github.com/boheastill/qoder-nix).
