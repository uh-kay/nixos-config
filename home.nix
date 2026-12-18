{ config, pkgs, ... }:

{
  home.username = "uhkay";
  home.homeDirectory = "/home/uhkay";

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ripgrep
    google-antigravity
    zed-editor
    discord
    helium
    keepassxc
    papers
    qbittorrent
    celluloid
    signal-desktop
    tokei
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake /home/uhkay/nixos-config#nixos";
      update = "nix flake update --flake /home/uhkay/nixos-config && rebuild";
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "uh-kay";
      email = "konstantius.kevin@gmail.com";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Catppuccin Mocha";
    };
  };

  programs.direnv.enable = true;

  programs.home-manager.enable = true;
}
