# pebble-mail

> English · [中文（简体）](README_zh_CN.md)

[Pebble](https://github.com/QingJ01/Pebble) is a local-first desktop email client built with Rust, Tauri, and React, packaged from the official Linux `.deb`.

Current version: 0.3.1.

Both the Nix attribute and the installed command are `pebble-mail`. The upstream desktop entry (`Pebble Mail.desktop`) uses `Exec=pebble-mail` and `Icon=pebble-mail` and declares support for `mailto:` links. The package preserves all upstream hicolor icon sizes.

The package uses `autoPatchelfHook` to resolve shared libraries and wraps the executable to expose GStreamer plugins, the GIO TLS backend, and the tray icon library.

## Supported accounts

Gmail, IMAP, POP3, and experimental Outlook accounts. Mail data, the search index, attachments, rules, and settings stay on your device by default.

## Update

```bash
./update.sh
```

To update to a specific version:

```bash
./update.sh 0.3.1
```
