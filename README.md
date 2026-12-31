# Pastor Rob's NixOS configuration

NixOS flake for Rob's machines. It manages whole NixOS systems, the Home Manager user environment, and optional development shells.

## Outputs

### NixOS systems

- `.#lonsdaleite` — ThinkPad X1 Carbon, `x86_64-linux`
- `.#t14s` — ITI work laptop, `aarch64-linux`

### Home Manager

- `homeConfigurations."rob@lonsdaleite"` — standalone Home Manager configuration for `rob@lonsdaleite` (used on non-NixOS hosts such as Debian)

### Development shells

```sh
nix develop .#<shell>
```

Available shells: `default`, `kernel`, `kernelNoRust`, `buildroot`, `python`, `nix`.
The flake exposes them for `x86_64-linux` and `aarch64-linux`.

## Repository layout

- `flake.nix`, `flake.lock` — flake entry point and locked dependencies.
- `feat/` — reusable NixOS feature modules: `base`, `comma`, `console`, `desktop`, `home-manager`, `net`, `printing`, `uniutils`, `virt`.
- `lonsdaleite/`, `t14s/` — host-specific configuration, hardware configuration, bootloader settings, binfmt emulation, and host workarounds.
- `users/` — per-host user account definitions.
- `home/` — Home Manager configuration. `rob@lonsdaleite.nix` is used both inside NixOS and as a standalone Home Manager configuration; `robadams@t14s.nix` is used by the `t14s` NixOS configuration.
- `shells.nix` — development shells.
- `feat/uniutils/` — local package definition for `uniutils`.

## Commands

Validate the flake:

```sh
nix flake check
```

Apply a NixOS configuration:

```sh
sudo nixos-rebuild switch --flake .#lonsdaleite
sudo nixos-rebuild switch --flake .#t14s
```

Build or apply the standalone Home Manager configuration:

```sh
nix build .#homeConfigurations."rob@lonsdaleite".activationPackage
nix run home-manager/master -- switch --flake .#rob@lonsdaleite
```

Enter a development shell:

```sh
nix develop .#nix
```

Enter the console-only boot target instead of the desktop session:

```sh
sudo nixos-rebuild switch --flake .#lonsdaleite --specialisation console
```

Format Nix files with the project's preferred formatter:

```sh
nixfmt <file.nix>
```

## Notes

- The desktop environment is optional at the module/import level; remove `feat/desktop.nix` from a host's imports for a console-only system.
- The `console` specialisation switches the system to `multi-user.target` while keeping the desktop-capable configuration available.
- `lonsdaleite/magic.nix` overlays `libinput` to `1.32.0` as a tap-to-click crash workaround.
- `lonsdaleite/binfmt.nix` enables `aarch64-linux` emulation on the x86_64 ThinkPad.
- Home Manager uses `backupFileExtension = "xbackup"`, so conflicting files are renamed with `.xbackup` rather than failing activation.
- Unfree packages are allowed in both NixOS and Home Manager configurations.
- The local AI tooling uses the Ollama service on `127.0.0.1:11434`: systemd user units `ollama` and `open-webui`; Claude Code uses `beam:cloud` and OpenCode uses `ollama/beam:cloud`. Keep those model names aligned with the Ollama models that are actually available.
- NixOS and Home Manager state versions are `25.11`. Do not bump them casually.
- NixOS and Home Manager packages come from the flake's locked `nixos-unstable` nixpkgs.
