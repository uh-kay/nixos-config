{ config, pkgs, ... }:

{
  home.username = "uhkay";
  home.homeDirectory = "/home/uhkay";

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ripgrep
    google-antigravity
    discord
    helium
    keepassxc
    papers
    qbittorrent
    celluloid
    signal-desktop
    tokei
    librewolf
    localsend
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      rebuild = "nh os switch";
      update = "nh os switch --update";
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

  programs.zed-editor = {
    enable = true;
    extensions = [
      "catppuccin"
      "catppuccin-icons"
      "gleam"
      "sql"
      "toml"
      "html"
      "git-firefly"
    ];
    extraPackages = with pkgs; [
      nixd
      gleam
    ];
    userSettings = {
      theme = {
        mode = "dark";
        light = "Catppuccin Latte";
        dark = "Catppuccin Mocha";
      };
      icon_theme = "Catppuccin Mocha";
      languages.Nix = {
        language_servers = [ "nixd" "!nil" ];
      };
    };
  };

  programs.direnv.enable = true;

  programs.home-manager.enable = true;
}
