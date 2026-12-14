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
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "uh-kay";
      email = "konstantius.kevin@gmail.com";
    };
  };

  programs.home-manager.enable = true;
}
