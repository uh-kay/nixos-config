# forticlient-vpn

Nix flake packaging the official **Fortinet FortiClient VPN** (free VPN-only edition) for `x86_64-linux`, with a NixOS module providing the `fctsched` systemd service, Electron GUI, GTK2 system tray, CLI wrappers, and desktop integration.

## Package Details

- **Edition:** FortiClient VPN (free VPN-only `.deb`)
- **Version:** `7.4.3.5411`
- **Architecture:** `x86_64-linux`
- **Execution model:** Unmodified upstream binaries run via `programs.nix-ld` so FortiClient's signed `exe.manifest` integrity hashes remain intact.

## Usage in NixOS (`flake.nix`)

Add `forticlient-vpn` as a flake input and import its NixOS module:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    forticlient-vpn = {
      url = "path:./forticlient-vpn";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, forticlient-vpn, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        forticlient-vpn.nixosModules.default
      ];
    };
  };
}
```

Then enable it in `configuration.nix`:

```nix
{
  nixpkgs.config.allowUnfree = true;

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
