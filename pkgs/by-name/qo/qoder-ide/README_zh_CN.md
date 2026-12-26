# qoder-ide

> 中文（简体） · [English](README.md)

[Qoder IDE](https://qoder.com/zh/ide) — 面向真实软件开发的 AI 原生 IDE。为闭源商业软件（`unfree`），目前仅支持 `x86_64-linux`。

上游已将 Qoder 拆分为多个独立产品：本包只安装 **Qoder IDE**。独立的 Qoder 应用由
[`qoder`](../qoder/README_zh_CN.md) 单独打包；独立的 `qoder` CLI 也不在本包内。IDE 自带的
CLI 桥接位于 `$out/share/qoder-ide/bin/qoder`。

## 维护说明

当前版本：1.44.1。上游有更新版本时，可以等待此处更新，或发起 Issue 通知。

上游发布新版本后，更新 `package.nix` 中的 `version` 和 `hash`。下载直链格式为：

```text
https://download.qoder.com/release/<version>/qoder-ide_amd64.deb
```

1.25.1 之前 IDE 的产物名为 `qoder_amd64.deb`，位于相同的 `release/<version>/` 路径下。该文件名随产品更名而变更，已不再发布，也不再受本打包仓库支持；旧的 `release/latest/qoder_amd64.deb` 地址仍可访问，但内容永远停留在更名前的 1.24.2。

获取 SRI 格式 hash：

```sh
nix store prefetch-file https://download.qoder.com/release/<version>/qoder-ide_amd64.deb

# 或使用 nix-prefetch-url 后转换
nix-prefetch-url https://download.qoder.com/release/<version>/qoder-ide_amd64.deb | xargs nix hash to-sri --type sha256
```

也可以直接运行更新脚本。无参数时会交叉校验两个来源并取较新的版本：更新日志页面
（[qoder.com/zh/changelog?type=ide](https://qoder.com/zh/changelog?type=ide)，其内嵌 JSON 列出了
所有发布版本）与官方 `release/latest/qoder-ide_amd64.deb` 的 `control` 元数据。之所以两者都查，
是因为下载用的 `latest` 别名可能滞后（上文那个被冻结的 `qoder_amd64.deb` 链接就是先例），
否则脚本会对过期版本报出「已是最新」。也可以手动指定版本：

```sh
./update.sh
./update.sh <version>
./update.sh -f <version>
```

如果目标版本与 `package.nix` 当前版本相同，脚本会直接退出，不重新计算 hash。使用 `-f` 或 `--force` 时必须提供版本号，并会强制重新计算 hash。

## 参考

本包参考了 [boheastill/qoder-nix](https://github.com/boheastill/qoder-nix) 的非官方打包。
