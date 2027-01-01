{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../forticlient-vpn/module.nix
    ../../synatudor/module.nix
  ];

  # Required by FortiClient's GTK2 tray binary (fortitray) on NixOS 26.11
  nixpkgs.config.problems.handlers."gtk+".broken = "ignore";

  services.forticlient-vpn = {
    enable = true;
    trayAutostart = false;
  };

  # Synaptics Tudor (06cb:00be) fingerprint reader via synaTudor TOD driver
  services.synatudor.enable = true;

  # Keep initial boot login (Plasma Login Manager / TTY) password-only so
  # KWallet auto-unlocks cleanly; fingerprint remains enabled for Plasma
  # lock screen (kde-fingerprint), sudo, and polkit.
  security.pam.services.login.fprintAuth = false;
}
