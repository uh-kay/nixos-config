# Installation & Usage

Personal NixOS 26.11 flake configuration with integrated Home Manager (`nixos`, `x86_64-linux`, KDE Plasma 6).

## Fresh NixOS Install

1. **Install NixOS** using the standard installer (EFI / `systemd-boot` is configured in `configuration.nix`).

2. **Clone this repository** to `/home/uhkay/nixos-config` (the path expected by `nh`):

   ```bash
   git clone https://github.com/uh-kay/nixos-config.git ~/nixos-config
   cd ~/nixos-config
   ```

3. **Replace `hardware-configuration.nix`** with the one generated for your machine:

   ```bash
   cp /etc/nixos/hardware-configuration.nix ./hardware-configuration.nix
   ```

   *(If installing on a different machine or for a different user, review `time.timeZone`, `networking.hostName`, and `users.users` in `configuration.nix`, plus `home.username` and Git settings in `home.nix`.)*

4. **Apply the configuration:**

   ```bash
   sudo nixos-rebuild switch \
     --flake .#nixos \
     --option experimental-features "nix-command flakes"
   ```

5. **Reboot** into Plasma 6.

## Day-to-Day Usage

Once switched, flakes and `nh` are enabled along with shell aliases in `home.nix`:

| Command | Action |
| --- | --- |
| `rebuild` (`nh os switch`) | Rebuild and activate configuration changes |
| `update` (`nh os switch --update`) | Update `flake.lock` inputs and rebuild |
| `nh os build` | Build without activating (dry test) |
| `nix flake check` | Validate flake evaluation |

> **Note:** Flakes only see Git-tracked files. Run `git add <file>` before rebuilding whenever you add a new file.
