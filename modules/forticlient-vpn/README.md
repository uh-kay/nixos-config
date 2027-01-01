# forticlient-vpn

Local NixOS module and package for the official **Fortinet FortiClient VPN** (free VPN-only edition) on `x86_64-linux`, providing the `fctsched` systemd service, Electron GUI, GTK2 system tray, CLI wrappers, and desktop integration.

## Package Details

- **Edition:** FortiClient VPN (free VPN-only `.deb`)
- **Version:** `7.4.3.5411`
- **Architecture:** `x86_64-linux`
- **Execution model:** Unmodified upstream binaries run via `programs.nix-ld` so FortiClient's signed `exe.manifest` integrity hashes remain intact.

## Usage

This module is automatically imported via `modules/default.nix` in `flake.nix`. Enable it on a host (e.g., `hosts/laptop/default.nix`):

```nix
{
  # Required by FortiClient's GTK2 tray binary (fortitray) on NixOS 26.11
  nixpkgs.config.problems.handlers."gtk+".broken = "ignore";

  services.forticlient-vpn.enable = true;
}
```

### Optional Module Settings

- `services.forticlient-vpn.trayAutostart` (default: `true`): Autostart `fortitray` on graphical login.
- `services.forticlient-vpn.enableSamlUrlHandler` (default: `true`): Register `fabricagent://` and `forticlient://` URL handlers and `/usr/bin/xdg-open` for SAML SSO.
- `services.forticlient-vpn.gnomeKeyring.enable` (default: `false`): Enable `gnome-keyring` (leave `false` on KDE Plasma where KWallet provides Secret Service).
- `services.forticlient-vpn.extraLibraries` (default: `[]`): Extra libraries added to `programs.nix-ld.libraries`.

## Provided Commands & Services

- `forticlient-gui` — Launches the FortiClient VPN Electron GUI (also available from the application launcher as **FortiClient VPN**).
- `forticlient` — FortiClient CLI (`forticlient-cli`).
- `fortivpn` — FortiVPN CLI.
- `forticlient-tray` — System tray daemon (`fortitray`).
- `forticlient.service` — Root scheduler daemon (`fctsched`). After upgrading the package, restart manually with `sudo systemctl restart forticlient`.

## Updating to a Newer Version

Check the latest official `.deb` redirect URL and compute its SRI hash:

```bash
curl -fsSLI https://links.fortinet.com/forticlient/deb/vpnagent | grep -i ^location:
nix store prefetch-file https://filestore.fortinet.com/forticlient/downloads/forticlient_vpn_<VERSION>_amd64.deb
```

Update `version` and `hash` in `package.nix`.
