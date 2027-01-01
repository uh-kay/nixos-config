# AGENTS.md

Guidance for AI coding agents working in this repository.

## Overview

Personal **NixOS 26.11** flake configuration with integrated **Home Manager** for hosts `pc`, `laptop`, and `laptop-2` (`x86_64-linux`) and user `uhkay`.

- Desktop: KDE Plasma 6
- Theme preference: Catppuccin Mocha (Ghostty, Zed)
- Rebuild helper: `nh` (configured for `/home/uhkay/nixos-config`)

## Repository Structure

| File | Purpose |
| --- | --- |
| `flake.nix` | Flake inputs (`nixpkgs`, `home-manager`, `plasma-manager`) and `nixosConfigurations.{pc,laptop,laptop-2}` outputs. |
| `flake.lock` | Pinned flake input revisions. |
| `configuration.nix` | Shared system-level NixOS configuration: boot, kernel, networking, Bluetooth, PipeWire, Plasma 6, `nh`, overlays, and system modules (e.g., `programs.localsend`). |
| `home.nix` | User-level Home Manager configuration for `uhkay`: user packages, `bash`, `git`, `gh`, `ghostty`, `zed-editor`, `direnv`, and custom XDG desktop entries. |
| `hosts/<host>/default.nix` | Per-host NixOS entrypoint (hardware import and host-specific settings) for `pc`, `laptop`, and `laptop-2`. |
| `hosts/<host>/hardware-configuration.nix` | Auto-generated hardware scan (`nixos-generate-config`). **Do not edit manually.** |
| `modules/` | Custom local NixOS modules (`modules/default.nix` imports each `modules/<name>/`, containing `default.nix` and `package.nix`), imported globally by `flake.nix` and toggled per host via `services.<name>.enable`. |
| `pkgs/` | Standalone custom user packages called from `home.nix`. |

## Common Commands

> **Git-tracked flake:** Nix only sees files tracked by Git. Run `git add <file>` before building or checking if you create new files.

- **Check flake evaluation:**
  ```bash
  nix flake check
  ```
- **Dry-build the system without activating (safe verification):**
  ```bash
  nh os build -H <host>
  ```
  (Use `pc`, `laptop`, or `laptop-2` for `<host>`; equivalent to `nixos-rebuild build --flake .#<host>`.)
- **Switch to the new configuration (requires `sudo` — only run when explicitly asked):**
  ```bash
  nh os switch -H <host>
  ```
  (User shell alias: `rebuild`, which automatically includes `-H <host>`.)
- **Update inputs and switch (only run when explicitly asked):**
  ```bash
  nh os switch --update -H <host>
  ```
  (User shell alias: `update`, which automatically includes `-H <host>`. To update lockfile only: `nix flake update` or `nix flake update <input>`.)

## Conventions & Rules

### Where to Place Changes

- **`configuration.nix`**: Shared system services, kernel/boot settings, desktop environment, MIME defaults, firewall rules, `nixpkgs.overlays`, and NixOS modules.
- **`hosts/<host>/default.nix`**: Per-machine settings (hardware import and host-specific service/hardware overrides).
- **`modules/<name>/`**: Self-contained custom NixOS modules (`default.nix` + `package.nix`) registered in `modules/default.nix`.
- **`pkgs/`**: Standalone custom user packages without system service integration.
- **`home.nix`**: User-installed applications (`home.packages`), shell aliases, editor/terminal settings, Git/GitHub config, and user `.desktop` entries (`xdg.desktopEntries` / `xdg.dataFile`).
- **`flake.nix`**: External flake inputs. Add `inputs.nixpkgs.follows = "nixpkgs";` on new inputs unless there is a specific reason not to.

### NixOS & Home Manager Details

- **Shared `pkgs`**: `home-manager.useGlobalPkgs = true` and `home-manager.useUserPackages = true` are enabled in `flake.nix`.
  - `nixpkgs.config.allowUnfree = true` and `nixpkgs.overlays` are defined in `configuration.nix` and automatically apply to `home.nix`.
  - Do **not** set `nixpkgs.config` or `nixpkgs.overlays` inside `home.nix`.
- **Prefer NixOS modules when system integration is needed**: For apps requiring firewall rules, udev rules, or daemons (e.g., `programs.localsend` with `openFirewall = true`), enable the NixOS module in `configuration.nix` rather than only adding the package to `home.packages`.
- **Never modify state versions**: Do not change `system.stateVersion = "26.11"` in `configuration.nix` or `home.stateVersion = "26.11"` in `home.nix`.
- **Never edit `hosts/<host>/hardware-configuration.nix`**: Keep hardware overrides in `hosts/<host>/default.nix` or `configuration.nix`.
- **Keep configuration declarative**: Manage app settings, desktop entries, and overrides in Nix rather than instructing manual edits under `~/.config`.
- **Zed Nix LSP**: `programs.zed-editor` intentionally uses `nixd` and disables `nil` (`language_servers = [ "nixd" "!nil" ]`). Preserve this unless asked to change it.

## Verification Checklist

Before finishing a change:

1. Ensure any newly created files are staged with `git add` if they need to be evaluated by Nix.
2. Run `nix flake check` or `nh os build` to verify the configuration evaluates and builds cleanly (unless blocked by environment/network constraints, in which case report clearly).
3. Do not run `nh os switch` or `nixos-rebuild switch` unless the user explicitly asks to apply the configuration.

## Commit Message Convention

- **Draft a commit message** after finishing changes (unless the user only asked a question), without running `git commit` unless asked.
- **Keep the commit title (subject line) lowercase** (e.g. `add snapshot filtering`, `improve catppuccin mocha icon`).
- Writing a detailed commit body explaining what changed and why is encouraged whenever helpful—just keep the title line lowercase.
