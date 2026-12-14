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
    ghostty
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake /home/uhkay/nixos-config#nixos";
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "uh-kay";
      email = "konstantius.kevin@gmail.com";
    };
  };

  programs.ghostty = {
    themes = "Catppuccin Mocha";
  };

  programs.home-manager.enable = true;
}
