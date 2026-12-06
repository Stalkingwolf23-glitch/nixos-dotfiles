<div align="center">

# NixOS Dotfiles

Personal NixOS configuration, flake inputs managed by pnix. Highly opinionated and declarative

[![NixOS](https://img.shields.io/badge/NixOS-unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![pnix](https://img.shields.io/badge/inputs-pnix-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](https://github.com/bunny-systems/pnix)
[![nix](https://img.shields.io/badge/Nix-Lix-d690e0?style=for-the-badge&logo=nixos&logoColor=24273a)](https://lix.systems/)
[![Umbriel](https://img.shields.io/badge/compositor-Umbriel-89B4FA?style=for-the-badge)](https://github.com/...)

</div>

---
![Desktop](https://github.com/Stalkingwolf23-glitch/nixos-dotfiles/blob/assets/screenshots/screenshot_20260814_005915.png)
---

## Overview
```
.
├── .pnix
├── modules
│   ├── applications
│   ├── desktop
│   ├── gaming
│   ├── hosts
│   ├── networking
│   ├── security
│   ├── services
│   ├── style
│   ├── system
│   └── terminal
└── flake.nix
```

- `flake.nix` resolves inputs through pnix and recursively loads `.nix` files under `modules/`, excluding `_`-prefixed files and directories.
- Each loaded file returns output attributes and receives `inputs`, `self`, `lib`, and `user`. Files can export multiple modules under `modules.nixos.<category>.<name>` and `modules.home.<category>.<name>`.
- Each exact module path has one definition owner. Hosts and users import a category with `builtins.attrValues self.modules.<class>.<category>`, or select individual modules. Categories contain module values directly; an aggregate must not import a category containing itself.
- `modules/hosts/` defines `nixosConfigurations` and selects the existing shared and host-specific groups. Normal NixOS and Home Manager module merging still applies inside those evaluations.
- `pins.*` declarations remain alongside their configuration and are collected by pnix; they are not exported as flake outputs.
