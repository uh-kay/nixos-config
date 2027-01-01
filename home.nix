{ pkgs, lib, host, ... }:

let
  helium = pkgs.callPackage ./pkgs/helium.nix { };
in
{
  home.username = "uhkay";
  home.homeDirectory = "/home/uhkay";

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ripgrep
    (callPackage ./pkgs/antigravity.nix { })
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
    foliate
    (callPackage ./pkgs/dbx.nix { })
  ];

  home.shellAliases = {
    rebuild = "nh os switch -H ${host}";
    update = "nh os switch --update -H ${host}";
  };

  programs.bash.enable = true;

  programs.zsh.enable = true;

  programs.starship.enable = true;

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
      font-family = "Maple Mono NF";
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
      buffer_font_family = "Maple Mono NF";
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
    exec = "${lib.getExe helium} --app=https://music.youtube.com";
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

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "org.kde.breezedark.desktop";

    # Disable the default top-left Overview hot corner (9 = ElectricNone)
    configFile.kwinrc."Effect-overview".BorderActivate = 9;

    # Use KRunner at top center and bind Meta to launch it (freeing Meta from Application Launcher)
    krunner = {
      position = "top";
      shortcuts.launch = [
        "Meta"
        "Alt+Space"
        "Alt+F2"
      ];
    };
    shortcuts.plasmashell."activate application launcher" = "Alt+F1";

    kscreenlocker =
      let
        laptopSettings = {
          autoLock = true;
          timeout = 5; # minutes
          lockOnResume = true;
        };
      in
      {
        laptop = laptopSettings;
        laptop-2 = laptopSettings;
        pc = {
          autoLock = false;
          lockOnResume = false;
        };
      }.${host};

    powerdevil =
      let
        sleepAfter30Min = {
          autoSuspend = {
            action = "sleep";
            idleTimeout = 1800; # seconds (30 minutes)
          };
        };
        noSleep = {
          autoSuspend.action = "nothing";
        };
        laptopSettings = {
          AC = sleepAfter30Min;
          battery = sleepAfter30Min;
          lowBattery = sleepAfter30Min;
        };
      in
      {
        laptop = laptopSettings;
        laptop-2 = laptopSettings;
        pc = {
          AC = noSleep;
          battery = noSleep;
          lowBattery = noSleep;
        };
      }.${host};
  };

  programs.direnv = {
    enable = true;
    config.global.hide_env_diff = true;
  };

  programs.home-manager.enable = true;
}
