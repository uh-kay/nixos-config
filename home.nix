{ config, pkgs, lib, host, ... }:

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
    evince # Switched from papers due to missing bookmark feature
    nautilus
    qbittorrent
    celluloid
    signal-desktop
    tokei
    librewolf
    jq
    mediawriter
    pinta
    yaak
    (callPackage ./pkgs/dbx.nix { })
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      rebuild = "nh os switch -H ${host}";
      update = "nh os switch --update -H ${host}";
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
      "php"
      "git-firefly"
    ];
    extraPackages = with pkgs; [
      nixd
      gleam
      phpantom-lsp
    ];
    userSettings = {
      theme = {
        mode = "dark";
        light = "Catppuccin Latte";
        dark = "Catppuccin Mocha";
      };
      icon_theme = "Catppuccin Mocha";
      languages = {
        Nix = {
          language_servers = [ "nixd" "!nil" ];
        };
        PHP = {
          language_servers = [
            "phpantom"
            "!phpactor"
            "!intelephense"
            "!phptools"
            "..."
          ];
        };
      };
    };
  };

  xdg.desktopEntries.youtube-music = {
    name = "YouTube Music";
    genericName = "Music Player";
    comment = "Stream music on YouTube Music";
    exec = "${lib.getExe pkgs.helium} --app=https://music.youtube.com";
    icon = "${pkgs.writeText "youtube-music.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 192 192">
        <circle cx="96" cy="96" r="88" fill="#FF0000"/>
        <circle cx="96" cy="96" r="52" fill="none" stroke="#FFFFFF" stroke-width="8"/>
        <polygon points="82,70 82,122 124,96" fill="#FFFFFF"/>
      </svg>
    ''}";
    terminal = false;
    type = "Application";
    categories = [ "AudioVideo" "Audio" "Music" "Player" ];
    settings = {
      StartupWMClass = "chrome-music.youtube.com__-Default";
    };
  };

  xdg.dataFile."applications/antigravity.desktop".text = ''
    [Desktop Entry]
    Categories=Development;IDE;
    Comment=Next-generation agentic IDE
    Exec=antigravity %U
    Icon=antigravity
    MimeType=x-scheme-handler/antigravity;
    Name=Google Antigravity
    StartupNotify=true
    StartupWMClass=antigravity-app
    Type=Application
    Version=1.5
  '';

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "org.kde.breezedark.desktop";
  };

  programs.direnv.enable = true;

  programs.home-manager.enable = true;
}
