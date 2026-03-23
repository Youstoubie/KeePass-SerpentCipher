# Serpent Cipher for KeePass

Serpent Cipher is a plugin for **KeePass 2.x** that adds **Serpent (256-Bit Key)** as a database encryption cipher.

Originally created by **Timothy Redaelli**, this project is based on earlier work from the Twofish KeePass plugin by **SEG Tech**.

## Project Status

- Compatible target: **KeePass 2.09 and higher**
- Workspace refresh target: **KeePass 2.61**
- Readme upgrade date: **2026-03-23**
- Documentation and maintenance refresh: **coded by Codex**

## What This Plugin Does

This plugin registers a custom cipher engine in the KeePass cipher pool, which lets KeePass offer **Serpent (256-Bit Key)** as a selectable encryption option for compatible databases.

In short, this plugin makes it possible to use Serpent as the main database cipher inside KeePass.

## Main Features

- Adds **Serpent (256-Bit Key)** to KeePass
- Integrates through the official KeePass plugin API
- Uses a dedicated cipher UUID so KeePass can identify the engine correctly
- Validates the required **256-bit key** and **128-bit IV** sizes
- Uses the Serpent implementation shipped with this project
- Distributed as a standard `.plgx` KeePass plugin package

## What Is Serpent?

**Serpent** is a symmetric block cipher designed by **Ross Anderson, Eli Biham, and Lars Knudsen**. It was one of the finalists in the AES competition.

Important points:

- Block size: **128 bits**
- Supported key sizes in the cipher design: **128, 192, and 256 bits**
- This plugin exposes the **256-bit key** variant
- Serpent is known for a conservative design and a large safety margin

## Why Serpent Is Considered Secure

Serpent is widely respected because it was designed conservatively and uses **32 rounds**, giving it a stronger security margin than many more aggressive designs.

Why it is trusted:

- It received extensive public analysis during and after the AES process
- It was intentionally designed with extra margin against future attacks
- No practical public attack is known against the full 32-round Serpent cipher
- It supports strong modern keys, including **256-bit keys**

Serpent is strong, but database security still depends on more than the cipher alone. You still need:

- A strong master password or key file strategy
- A strong KeePass key derivation setup
- A secure operating system and device
- Safe handling of plugin files and database backups

## How It Is Implemented Here

This plugin is intentionally focused and small.

### KeePass integration

The plugin entry point registers the Serpent engine when KeePass loads the plugin.

Implementation note:

- `SerpentCipherExt.cs` adds the engine to `m_host.CipherPool`

### Cipher engine

The engine exposes:

- Display name: **Serpent (256-Bit Key)**
- Cipher UUID: **098563FF-DDF7-4F98-8619-8079F6DB897A**
- Key requirement: **32 bytes / 256 bits**
- IV requirement: **16 bytes / 128 bits**

Implementation note:

- `SerpentCipherEngine.cs` checks the key and IV sizes before creating the crypto stream

### Mode and padding

This implementation uses:

- Cipher mode: **CBC**
- Padding: **PKCS7**

### Crypto backend

The actual Serpent algorithm comes from the managed crypto code bundled in the `Crypto` folder and used through the `DotNetCrypt` namespace.

The plugin creates a .NET `CryptoStream` for encryption and decryption, which keeps the implementation integrated cleanly with KeePass.

## Compatibility

This plugin is intended for **KeePass 2.x**.

It is **not** intended for:

- KeePass 1.x
- KeePassXC
- Other password managers that do not support KeePass 2.x plugins

A `.plgx` plugin is compiled and loaded by the local KeePass installation. In most cases, placing `SerpentCipher.plgx` next to `KeePass.exe` or inside the KeePass `Plugins` folder is enough.

## Installation

1. Copy `SerpentCipher.plgx` to the same directory as `KeePass.exe`, or into the KeePass `Plugins` directory.
2. Start KeePass.
3. Let KeePass compile and load the plugin.
4. Choose **Serpent (256-Bit Key)** when creating or converting a compatible database.

## Recent Upgrade Notes

This repository received a maintenance refresh on **2026-03-23**.

Highlights:

- Improved release-script handling for locating `KeePass.exe`
- Improved archive creation behavior in the custom release script
- Expanded project documentation in Markdown
- Added a clearer explanation of compatibility, security, and implementation details
- Marked this update as **coded by Codex**

## Credits

- Original plugin author: **Timothy Redaelli**
- Based on work from the **Twofish Cipher for KeePass** plugin by **SEG Tech**
- Thanks to **Dominik Reichl** for KeePass
- Thanks to the **DotNetCrypt** implementation used by this project
- Documentation refresh dated **2026-03-23**, coded by **Codex**

## License

This repository includes the **GNU GENERAL PUBLIC LICENSE, Version 3, 29 June 2007** in `License.txt`.

Short version:

- You may study, share, and modify the code under the GPL terms
- Redistribution and derivative works must respect the GPL rules
- The software is provided **without warranty**

Please read the full `License.txt` file before redistribution or reuse.
