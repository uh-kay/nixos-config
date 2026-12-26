# Installation & Usage

Personal NixOS 26.11 flake configuration with integrated Home Manager (`pc` / `laptop`, `x86_64-linux`, KDE Plasma 6).

## Fresh NixOS Install

1. **Install NixOS** using the standard installer (EFI / `systemd-boot` is configured in `configuration.nix`).

2. **Clone this repository** to `/home/uhkay/nixos-config` (the path expected by `nh`):

   ```bash
   git clone https://github.com/uh-kay/nixos-config.git ~/nixos-config
   cd ~/nixos-config
   ```

3. **Add or update the host's `hardware-configuration.nix`** under `hosts/<host>/`:

   ```bash
   cp /etc/nixos/hardware-configuration.nix ./hosts/<host>/hardware-configuration.nix
   ```

   *(For a new machine, also create `hosts/<host>/default.nix`, register it in `flake.nix`, and stage the new files with `git add`. If installing for a different user, review `time.timeZone` and `users.users` in `configuration.nix`, plus `home.username` and Git settings in `home.nix`.)*

4. **Apply the configuration** (using `pc` or `laptop` for `<host>`):

   ```bash
   sudo nixos-rebuild switch \
     --flake .#<host> \
     --option experimental-features "nix-command flakes"
   ```

5. **Reboot** into Plasma 6.

## Day-to-Day Usage

Once switched, flakes and `nh` are enabled along with shell aliases in `home.nix`:

| Command | Action |
| --- | --- |
| `rebuild -H <host>` (`nh os switch -H <host>`) | Rebuild and activate configuration changes (`pc` or `laptop`) |
| `update -H <host>` (`nh os switch --update -H <host>`) | Update `flake.lock` inputs and rebuild (`pc` or `laptop`) |
| `nh os build -H <host>` | Build without activating (dry test) |
| `nix flake check` | Validate flake evaluation |

> **Note:** Flakes only see Git-tracked files. Run `git add <file>` before rebuilding whenever you add a new file.
