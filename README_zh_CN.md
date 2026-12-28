# nix-packages

> 中文（简体） · [English](README.md)

Mooling0602 的 [NUR](https://github.com/nix-community/NUR) 软件仓库，由 木泠 维护。未来可能会增加其他软件包。

## 使用方法

### 添加 flake 输入

```nix
{
  inputs.nix-packages.url = "github:Mooling0602/nix-packages";
  # ...
}
```

### NUR 示例

```nix
{ pkgs, ... }: {
  nixpkgs.overlays = [ (final: prev: {
    qoder-ide = (import (builtins.fetchTarball "https://github.com/Mooling0602/nix-packages/archive/main.tar.gz") { pkgs = final; }).qoder-ide;
  }) ];
}
```

## NixOS 模块

通过 `inputs.nix-packages.nixosModules.clash-nyanpasu` 导入 [Clash Nyanpasu 模块](pkgs/by-name/cl/clash-nyanpasu/README_zh_CN.md#nixos-模块)。桌面程序和特权服务默认均不启用。

## 二进制缓存

[NUR 二进制缓存工作流](.github/workflows/cachix.yml) 在 `x86_64-linux` 和 `aarch64-linux` 原生运行器上构建 `clash-nyanpasu`，只向 `mooling` 推送运行时闭包。两个架构分别使用独立的 [Cachix Pin](https://docs.cachix.org/pins)：`clash-nyanpasu-x86_64-linux` 和 `clash-nyanpasu-aarch64-linux`。每个架构最新发布的闭包在被替换前不会被垃圾回收。CI 会核验固定的路径和保留策略，并在任务摘要中记录提交和存储路径。

仅当推送至 `main` 的变更包含 `pkgs/by-name/cl/clash-nyanpasu/*.nix`（客户端或服务的包定义）时，才自动构建并发布。只修改其他软件包、文档、更新脚本或 NixOS 模块不会触发构建。无关推送也不会中断正在进行的发布。如果推送的最后一条提交属于 `ci(no-build):`、`ci(no-build)!:`、`docs` 或 `chore`，则仍跳过构建任务，后两者也包括带作用域或破坏性变更标记的形式。

在仓库的 Actions Secret `CACHIX_AUTH_TOKEN` 中设置有权向 `mooling` 推送和管理 Pin 的令牌。更新 Nixpkgs 后如需预热缓存，请在 `main` 上选择 **Run workflow** 并勾选 **publish**，不再使用空提交。未勾选 **publish** 时，手动运行只构建并估算压缩上传量，不发布。

CI 从[系统锁文件](https://github.com/Mooling0602/dms-starter/blob/refactor%21/flake.lock)读取根节点的 Nixpkgs 输入，不修改本仓库的锁文件。仅更新系统仓库不会触发此工作流。如果系统更新尚未推送，在系统仓库执行以下命令，将输出的单个 JSON 对象填入手动运行参数 `nixpkgs_lock`，或设置为 Actions 变量 `NIXPKGS_LOCK` 以供推送时使用：

```bash
jq -c '.nodes as $n | $n[$n[.root].inputs.nixpkgs].locked' flake.lock
```

手动参数优先于仓库变量。系统锁文件推送后，删除该变量即可恢复跟随。将任务摘要中的存储路径与系统仓库下 `nix eval --raw .#nixosConfigurations.mooling-laptop.config.programs.clash-nyanpasu.package.outPath` 的结果比较，只有路径一致才能复用缓存。

## 软件包列表

| 软件包 | 描述 |
| --- | --- |
| [`axolotl-launcher-bin`](pkgs/by-name/ax/axolotl-launcher-bin/README.md) | Axolotl Launcher，一款基于 Modrinth 生态构建的自由跨平台 Minecraft 启动器，来自官方 `.deb`（GPL-3.0，仅 x86_64-linux） |
| [`bakaxl`](pkgs/by-name/ba/bakaxl/README_zh_CN.md) | BakaXL，使用官方 Linux `.deb` 重新打包的 Minecraft 启动器（unfree，仅 x86_64-linux） |
| [`clash-nyanpasu`](pkgs/by-name/cl/clash-nyanpasu/README.md) | Clash Nyanpasu 2，支持订阅管理、内置 Mihomo/ClashRS 内核与 TUN 的桌面 Clash 客户端，从源码构建（GPL-3.0-or-later，x86_64-linux 和 aarch64-linux） |
| [`clawd-on-desk`](pkgs/by-name/cl/clawd-on-desk/README.md) | 桌面伴侣宠物，能实时响应 AI 编程助手会话（仅 x86_64-linux） |
| [`elyterminal`](pkgs/by-name/el/elyterminal/README.md) | 基于 GPUI 和 Ely 的 GPU 渲染终端，来自官方 `.deb`（MIT，仅 x86_64-linux） |
| [`niri-input-portal`](pkgs/by-name/ni/niri-input-portal/README.md) | 面向 niri 的 xdg-desktop-portal InputCapture 后端，让 Deskflow 这类键鼠共享软件能把本机键鼠与剪贴板推到另一台电脑；从上游源码构建（MIT，Linux） |
| [`openfic`](pkgs/by-name/op/openfic/README.md) | OpenFic，专为小说创作打造的 AI Native 写作工具，来自官方 tar.gz 发布产物（Apache-2.0，仅 x86_64-linux） |
| [`pebble-mail`](pkgs/by-name/pe/pebble-mail/README.md) | Pebble，一款本地优先的桌面邮件客户端，来自官方 `.deb`（AGPL-3.0，仅 x86_64-linux） |
| [`qoder`](pkgs/by-name/qo/qoder/README.md) | Qoder，面向人类与 AI 软件团队的智能体工作台，来自官方 `.deb`（unfree，仅 x86_64-linux） |
| [`qoder-ide`](pkgs/by-name/qo/qoder-ide/README.md) | Qoder IDE，面向真实软件开发的 AI 原生 IDE（unfree，仅 x86_64-linux） |
| [`startlive`](pkgs/by-name/st/startlive/README.md) | StartLive，绕过 B 站官方「直播姬」开播的桌面程序，从 GitHub release tag 构建（GPL-3.0，Linux） |
| [`xiaomi-mimo-desktop`](pkgs/by-name/xi/xiaomi-mimo-desktop/README.md) | 小米 MiMo 桌面客户端（Xiaomi MiMo Desktop），小米官方 AI 桌面智能体应用，来自官方 Linux `.deb`，以 FHS 沙箱运行（unfree，仅 x86_64-linux） |

原 `deepseek-harness`、`deepseek-harness-git` 和 `deepseek-harness-desktop` 软件包已迁移至 [deepseek-harness-linux](https://github.com/Mooling0602/deepseek-harness-linux)，现有用户请改用新项目。

## 许可证

MIT
