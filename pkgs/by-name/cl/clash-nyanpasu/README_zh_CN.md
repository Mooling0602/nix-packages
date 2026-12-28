# clash-nyanpasu

> 中文（简体） · [English](README.md)

[Clash Nyanpasu](https://nyanpasu.org/) 是一款支持订阅管理、代理组、连接查看与 TUN 的桌面 Clash 客户端。本包面向 `x86_64-linux` 和 `aarch64-linux` 从源码构建客户端和服务。

当前版本：2.0.1。

## 包内容

软件包安装桌面程序、`nyanpasu-service` 辅助程序、地理位置资源，并默认链接 Nixpkgs 中的 Mihomo 与 ClashRS 内核。Meow 不在 Nixpkgs 中，因此没有包含。源码下载完成后构建过程不再联网：上游原本在构建时下载的 proc-macro 与翻译插件资源已固定哈希并在本地打补丁。

在仓库根目录运行：

```bash
nix build .#clash-nyanpasu
./result/bin/clash-nyanpasu
```

可以通过 `withMihomo` 和 `withClashRs` 参数关闭对应的 Mihomo、ClashRS 内核；这些可选参数主要供只需要一种核心的下游配置使用。

## NixOS 模块

将本仓库添加为名为 `nix-packages` 的 Flake 输入，在 `nixosSystem` 的现有模块列表中加入此[模块](modules/nixos.nix)和配置。只需要桌面程序时，省略 `service` 配置块即可。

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

**只为你愿意授予 root 权限的用户启用服务。** 服务以 root 身份运行，可以执行用户数据目录中的内核。请将示例中的 `alice` 替换为受信任的桌面用户。模块会将指定用户加入 `nyanpasu` 组，准备所需目录和用户身份绑定，并设置 `elaina-nyanpasu-service` 开机启动。用户组变更后请注销并重新登录。

`programs.clash-nyanpasu` 下的选项：

| 选项 | 默认值 | 用途 |
| --- | --- | --- |
| `enable` | `false` | 安装桌面程序。 |
| `package` | 使用主机 `pkgs` 构建的本仓库软件包 | 可替换为同时提供桌面程序和 `nyanpasu-service` 的软件包。 |
| `service.enable` | `false` | 启用特权服务，需要同时设置 `enable = true`。 |
| `service.user` | `null` | 启用服务时必填，指定一个已声明 `isNormalUser = true` 的非 root 用户。 |
| `service.configDir` | `null` | 桌面程序配置目录，默认使用 `~/.config/clash-nyanpasu`。 |
| `service.dataDir` | `null` | 桌面程序数据目录，默认使用 `~/.local/share/clash-nyanpasu`。 |
| `service.localIpcPolicy` | `"disable"` | 通过 HTTP 控制内核（`"disable"`）、优先使用 Unix 套接字并允许回退到 HTTP（`"prefer"`），或强制使用 Unix 套接字（`"force"`）。 |

目录选项只告诉服务去哪里查找桌面程序的文件。如果自定义了 `XDG_CONFIG_HOME` 或 `XDG_DATA_HOME`，请将相应选项设为包含 `clash-nyanpasu` 子目录的绝对路径。

请按需在客户端中开启服务模式和 TUN。不要在 NixOS 上使用图形界面中的服务安装功能，它会写入 `/usr/bin` 和 `/etc/systemd/system`。模块不会修改防火墙、路由规则或桌面程序偏好设置。

## 更新

在本包目录下运行以下命令，需要 GitHub CLI（`gh`）、Python 3 和 Nix：

```bash
./update.sh                  # 最新发布版
./update.sh 2.0.1            # 指定版本
./update.sh --force 2.0.1    # 即使提交未变也重新获取哈希
```

脚本会解析发布标签对应的提交，默认跳过版本与提交均未变化的发布。源码、pnpm 和两组 Cargo 哈希均在临时副本中计算，只有构建成功后才会更新软件包文件和两份说明文档。
