# AGENTS.md

NixOS/Home Manager configuration flake for Rob's machines. Single host currently: `lonsdaleite` (`x86_64-linux`).

## Commands

- Validate all outputs: `nix flake check`
- Build Home Manager generation: `nix build .#homeConfigurations."rob@lonsdaleite".activationPackage`
- Apply on NixOS: `sudo nixos-rebuild switch --flake .#lonsdaleite`
- Apply standalone Home Manager (Debian/non-NixOS): `nix run home-manager/master -- switch --flake .#rob@lonsdaleite`
- Dev shell with Nix tooling (nixd, nixfmt, statix, deadnix): `nix develop .#nix`
- Format Nix: `nixfmt <file.nix>` (RFC 166 style; no `formatter` output is defined in the flake)
- Never run `find /` or search outside the project directory.
- To locate files in the project, use the glob/grep tools, or `rg --files` / `fd` scoped to `.`
- To find a program, use `command -v <name>` or `which <name>`, never a filesystem search.
- This is NixOS: system config is in ~/nixos-gemini, packages live in /nix/store — do not search /nix/store.
- Do not search ~/gdrive

There is no test suite. `nix flake check` plus the targeted build above are the practical verification. Builds leave a `result` symlink in the repo root; it is gitignored.

## Structure

- `flake.nix` — host table `hosts`; `nixos = true` emits a NixOS system from `./configuration.nix`; every host gets `rob@<host>` Home Manager config from `./home`.
- `configuration.nix` — base NixOS system; imports `hardware-configuration.nix` (generated), plus `desktop.nix`, `printing.nix`, `magic.nix`, and `home-manager.nix`.
- `home/default.nix` — shared user environment used both as a NixOS module and standalone.
- `shells.nix` — dev shells: `default`, `kernel`, `kernelNoRust`, `buildroot`, `python`, `nix`.
- `home-manager.nix` — wires Home Manager into NixOS with `useGlobalPkgs`/`useUserPackages`.

## Quirks and constraints

- All NixOS hosts share the same `./configuration.nix` and the hostname is hardcoded to `lonsdaleite`; adding another NixOS host requires changing that or threading the host name through.
- `hardware-configuration.nix` is machine-generated for this ThinkPad. Do not hand-edit; its mounts (`/data`, `/debian`, `/ubuntu`, `/home` bind) are host-specific.
- Desktop is optional at the import level: remove `./desktop.nix` from `configuration.nix` for a headless/console system.
- `magic.nix` overlays libinput to 1.32.0 as a tap-to-click crash workaround; keep it unless deliberately testing a fix.
- Home Manager has `backupFileExtension = "backup"`, so conflicting existing files become `.backup` instead of failing activation.
- Unfree packages are allowed in both the system and Home Manager (`allowUnfree = true`).
- AI tooling is tied to the local Ollama service on `127.0.0.1:11434` (systemd user units `ollama` and `open-webui`; Claude Code uses `beam:cloud`, OpenCode uses `ollama/beam:cloud`). Do not rename these models unless the corresponding Ollama model exists.
- State versions are `25.11` for both NixOS and Home Manager; do not bump casually.
- NixOS and Home Manager package sets come from the flake's locked nixpkgs (`nixos-unstable`).

## Shell & NixOS Rules
- NEVER run `find /` or `find /nix/store` (the Nix store has millions of files and will stall).
- To locate files or binaries in nixpkgs, use `nix-locate <pattern>` or `nix eval` instead of scanning `/nix/store`.
- Scope any `find`, `rg`, or `fd` commands strictly to the current project directory (`.`).
