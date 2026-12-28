# pebble-mail

> 中文（简体） · [English](README.md)

[Pebble](https://github.com/QingJ01/Pebble)，一款基于 Rust、Tauri 与 React 构建的本地优先桌面邮件客户端，打包自官方 Linux `.deb`。

当前版本：0.3.1。

Nix 属性名和安装后的启动命令均为 `pebble-mail`。上游桌面入口（`Pebble Mail.desktop`）使用 `Exec=pebble-mail` 和 `Icon=pebble-mail`，并声明支持 `mailto:` 链接。本包保留上游提供的所有尺寸的 hicolor 图标。

本包通过 `autoPatchelfHook` 解析动态库依赖，并使用启动包装器为程序提供 GStreamer 插件、GIO TLS 后端和托盘图标库。

## 支持的账户

Gmail、IMAP、POP3 以及实验性的 Outlook 账户。邮件数据、搜索索引、附件、规则与设置默认全部保存在本地设备上。

## 更新

```bash
./update.sh
```

更新到指定版本：

```bash
./update.sh 0.3.1
```
