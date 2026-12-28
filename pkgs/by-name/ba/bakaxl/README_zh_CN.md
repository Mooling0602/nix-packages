# BakaXL

> [English](README.md) · 简体中文

[BakaXL](https://github.com/BakaXL-Launcher/BakaXL) 是一款 Minecraft 启动器。本包重新封装[官方 Linux 发行版](https://github.com/BakaXL-Launcher/BakaXL/releases/latest)，保留上游提供的桌面入口、图标和 Tauri GStreamer 插件。

当前版本：4.0.4。

## 使用方法

在仓库根目录运行：

```bash
nix run .#bakaxl
```

按[根文档](../../../../README_zh_CN.md)添加 flake 输入后，将 `inputs.nix-packages.packages.x86_64-linux.bakaxl` 加入 `environment.systemPackages`。随后可运行 `bakaxl` 或从应用菜单打开 BakaXL。

## 运行条件

- 仅支持 `x86_64-linux`。上游没有提供 Linux ARM64 二进制包，也没有提供可用于自行构建的启动器源码。
- 本包标记为 `unfree`。仓库的 flake 已允许非自由软件。如果使用自己的 Nixpkgs 实例导入本仓库，请在该实例中允许 `bakaxl` 和 `bakaxl-unwrapped`。

## Nix 选项

| 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `enableFHS` | `false` | 默认使用原生 Nix 包装。启用后可使用外部下载的 Linux Java 运行时。 |
| `webkitRenderDevice` | `null` | 两种模式下均可指定 WebKit 渲染设备的绝对路径。默认保留 `WEBKIT_WEB_RENDER_DEVICE_FILE`，指定路径时覆盖该变量，不改变 Minecraft 的显卡选择或禁用硬件加速。 |
| `jdks` | `[ jdk25 jdk21 jdk17 jdk8 ]` | 与 Nixpkgs 中的 Prism Launcher 一样，默认附带四个 JDK。首项决定启动器的 `java` 和 `JAVA_HOME`，不影响系统设置。实例可单独选择其他版本。 |

在 NixOS 配置中用 `.override` 组合这些选项。只保留需要修改的项，并将示例显卡路径替换为[本机的渲染节点](#混合显卡故障排查)。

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
> `jdks` **替换整个默认列表，不会与默认列表合并**。如果省略实例所需的版本，可能没有兼容的 Java 可用。`jdks = [ ];` 不附带任何 Java，保留继承的 Java 环境，需要自行提供兼容的运行时。每个主版本最多指定一个 JDK。

### Java 运行时路径

- `enableFHS = false;`（默认）：使用随包附带或系统中由 Nix 提供的 Java。包装器将各 JDK 加入 `PATH`。若未自动识别某个版本，可以在包输出的 `share/bakaxl/jvm/java-<主版本>` 目录下手动选择 `bin/java`。普通 Linux 发行版的 Java 下载包可能无法直接在 NixOS 上运行。
- `enableFHS = true;`：通过 Bubblewrap 为从外部下载的 x86_64 Linux Java 运行时提供标准 Linux 路径，需要用户命名空间。启动器环境内附带的 Java 路径为 `/usr/lib/jvm/java-<主版本>/bin/java`。

两种模式都不会禁用 BakaXL 自身的下载逻辑，也不会改写已有实例的设置。

## 混合显卡故障排查

如果 BakaXL 窗口透明、出现 Wayland `Error 71` 或提示无法创建 GBM 缓冲区，可以尝试为 WebKit 指定另一块显卡。先用 `pciutils` 提供的 `lspci` 查询显卡的 PCI 地址，再找到本机对应的渲染节点：

```bash
lspci -nn | grep -Ei "VGA|3D controller|Display controller"
ls -l /dev/dri/by-path/*-render
```

例如，核显的 PCI 地址为 `00:02.0` 时，可以在仓库根目录运行以下命令。请将示例路径替换为本机对应的路径。相比 `renderD128` 这样的编号，PCI 路径更稳定。

```bash
WEBKIT_WEB_RENDER_DEVICE_FILE=/dev/dri/by-path/pci-0000:00:02.0-render nix run .#bakaxl
```

如果界面恢复正常，请在上方的 [Nix 选项](#nix-选项)中将 `webkitRenderDevice` 设为测试通过的路径。

## 更新

在本目录运行 `./update.sh` 跟踪最新正式版，也可以指定版本号。脚本需要已通过 GitHub 身份验证的 `gh`、`jq` 和 Nix。脚本依据 GitHub 发布文件的摘要校验 Linux DEB，再更新包定义和两份说明文档。如果同一版本的文件发生变化，请核实后再使用 `./update.sh --force VERSION`。
