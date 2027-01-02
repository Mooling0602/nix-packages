# clash-nyanpasu-nightly

> 中文（简体） · [English](README.md)

本包从 [Clash Nyanpasu 的 `pre-release` 标签](https://github.com/libnyanpasu/clash-nyanpasu/releases/tag/pre-release)对应的提交构建 Linux 夜间版，支持 `x86_64-linux` 和 `aarch64-linux`。更新时解析一次标签并固定完整提交和依赖哈希，不追踪分支，也不会在求值时查询 GitHub。

当前版本：2.1.1-alpha.20270101153341.gd25cb3d。

## 使用

```bash
nix build .#clash-nyanpasu-nightly
./result/bin/clash-nyanpasu
```

夜间版和[稳定版](../clash-nyanpasu/README_zh_CN.md)使用相同的可执行文件名和用户目录。请勿将两者安装到同一环境。切换前请退出客户端并备份配置。夜间版启用上游的 `nightly` 特性，默认内核仍来自 Nixpkgs。更换客户端不会自动升级 ClashRS，也不保证兼容 Mihomo 的 DNS 语法。

本包包含 `nyanpasu-cli`、Bash、Fish 和 Zsh 的补全脚本，以及配套的智能体技能。将本包安装到用户环境后即可通过 `PATH` 调用命令行工具。无需启动桌面客户端，就能用以下命令检查“集成”页面的两项状态：

```bash
./result/bin/nyanpasu-cli --json install --check
./result/bin/nyanpasu-cli --json skill status
```

使用现有的 [NixOS 模块](../clash-nyanpasu/README_zh_CN.md#nixos-模块)时，设置 `package` 即可同时替换客户端和模块使用的服务程序。`withMihomo` 和 `withClashRs` 与稳定版相同。

```nix
programs.clash-nyanpasu = {
  enable = true;
  package = inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.clash-nyanpasu-nightly;
};
```

## 更新

```bash
./update.sh
./update.sh --force
```

在本目录运行 `./update.sh`。脚本解析 `pre-release` 标签，根据提交的 UTC 时间和短哈希生成 Linux 版本号。提交未变时默认跳过，使用 `--force` 可重新计算哈希。仓库的批量更新脚本也会运行此脚本。

本地更新会下载源码、pnpm 依赖及客户端和服务的 Cargo 依赖，消耗网络流量和磁盘空间，但不会编译客户端或服务。四组哈希全部获取成功后，脚本才写入包定义和双语说明。更新成功不代表编译通过。审核后的构建定义推送到 `main` 后，[缓存工作流](../../../../README_zh_CN.md#二进制缓存)负责在两种架构上分别构建并发布缓存。
