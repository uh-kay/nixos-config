{ ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Required by FortiClient's GTK2 tray binary (fortitray) on NixOS 26.11
  nixpkgs.config.problems.handlers."gtk+".broken = "ignore";

  services.forticlient-vpn = {
    enable = true;
    trayAutostart = false;
  };
}
