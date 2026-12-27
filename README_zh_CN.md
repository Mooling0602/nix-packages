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

## 软件包列表

| 软件包 | 描述 |
| --- | --- |
| [`axolotl-launcher-bin`](pkgs/by-name/ax/axolotl-launcher-bin/README.md) | Axolotl Launcher，一款基于 Modrinth 生态构建的自由跨平台 Minecraft 启动器，来自官方 `.deb`（GPL-3.0，仅 x86_64-linux） |
| [`clash-nyanpasu`](pkgs/by-name/cl/clash-nyanpasu/README.md) | Clash Nyanpasu 2，支持订阅管理、内置 Mihomo/ClashRS 内核与 TUN 的桌面 Clash 客户端，从源码构建（GPL-3.0-or-later，仅 x86_64-linux） |
| [`clawd-on-desk`](pkgs/by-name/cl/clawd-on-desk/README.md) | 桌面伴侣宠物，能实时响应 AI 编程助手会话（仅 x86_64-linux） |
| [`elyterminal`](pkgs/by-name/el/elyterminal/README.md) | 基于 GPUI 和 Ely 的 GPU 渲染终端，来自官方 `.deb`（MIT，仅 x86_64-linux） |
| [`niri-input-portal`](pkgs/by-name/ni/niri-input-portal/README.md) | 面向 niri 的 xdg-desktop-portal InputCapture 后端，让 Deskflow 这类键鼠共享软件能把本机键鼠与剪贴板推到另一台电脑；从上游源码构建（MIT，Linux） |
| [`openfic`](pkgs/by-name/op/openfic/README.md) | OpenFic，专为小说创作打造的 AI Native 写作工具，来自官方 tar.gz 发布产物（Apache-2.0，仅 x86_64-linux） |
| [`pebble-mail`](pkgs/by-name/pe/pebble-mail/README.md) | Pebble，一款本地优先的桌面邮件客户端，来自官方 `.deb`（AGPL-3.0，仅 x86_64-linux） |
| [`qoder`](pkgs/by-name/qo/qoder/README.md) | Qoder，面向人类与 AI 软件团队的智能体工作台，来自官方 `.deb`（unfree，仅 x86_64-linux） |
| [`qoder-ide`](pkgs/by-name/qo/qoder-ide/README.md) | Qoder IDE，面向真实软件开发的 AI 原生 IDE（unfree，仅 x86_64-linux） |
| [`reasonix-desktop`](pkgs/by-name/re/reasonix-desktop/README.md) | DeepSeek-Reasonix 推理增强器的桌面应用（仅 x86_64-linux） |
| [`startlive`](pkgs/by-name/st/startlive/README.md) | StartLive，绕过 B 站官方「直播姬」开播的桌面程序，从 GitHub release tag 构建（GPL-3.0，Linux） |
| [`xiaomi-mimo-desktop`](pkgs/by-name/xi/xiaomi-mimo-desktop/README.md) | 小米 MiMo 桌面客户端（Xiaomi MiMo Desktop），小米官方 AI 桌面智能体应用，来自官方 Linux `.deb`，以 FHS 沙箱运行（unfree，仅 x86_64-linux） |

原 `deepseek-harness`、`deepseek-harness-git` 和 `deepseek-harness-desktop` 软件包已迁移至 [deepseek-harness-linux](https://github.com/Mooling0602/deepseek-harness-linux)，现有用户请改用新项目。

## 许可证

MIT
