# NixOS module for Fortinet FortiClient VPN (free VPN-only edition).
#
# Runs the unmodified FortiClient daemons, tray, CLI, and Electron GUI via
# nix-ld, syncs the writable /opt/forticlient tree on activation, and provides
# the forticlient.service systemd unit and desktop integration.
{ config, pkgs, lib, ... }:

let
  cfg = config.services.forticlient-vpn;

  nixLdLib = "/run/current-system/sw/share/nix-ld/lib";

  # Shared libraries required by FortiClient VPN 7.4.x daemons, GTK2 tray,
  # and Electron 28 GUI (verified against ELF DT_NEEDED and dlopen lookups).
  baseLibraries = with pkgs; [
    # Core runtime & daemon dependencies
    acl
    attr
    bzip2
    curl
    glibc
    libsodium
    libssh
    libxml2
    openssl
    stdenv.cc.cc
    systemd
    util-linux
    xz
    zlib
    zstd

    # Tray (GTK2 + AppIndicator + libnotify) & Secret Service
    glib
    gtk2-x11
    libappindicator-gtk3
    libayatana-appindicator
    libnotify
    libsecret

    # Electron GUI dependencies
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    gtk3
    harfbuzz
    libGL
    libdrm
    libgbm
    libxkbcommon
    mesa
    nspr
    nss
    pango

    # X11 / XWayland libraries
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
  ];

  mkNixLdWrapper = name: target:
    pkgs.writeShellScriptBin name ''
      export NIX_LD="${nixLdLib}/ld.so"
      export NIX_LD_LIBRARY_PATH="${nixLdLib}"
      exec ${target} "$@"
    '';

  fctCli = mkNixLdWrapper "forticlient" "/opt/forticlient/forticlient-cli";
  fctVpn = mkNixLdWrapper "fortivpn" "/opt/forticlient/fortivpn";
  fctTray = mkNixLdWrapper "forticlient-tray" "/opt/forticlient/fortitray";
  fctGui = pkgs.writeShellScriptBin "forticlient-gui" ''
    export NIX_LD="${nixLdLib}/ld.so"
    export NIX_LD_LIBRARY_PATH="${nixLdLib}"
    # Ensure fortitray is running so certificate, disclaimer, and MFA prompts appear
    # even when trayAutostart is disabled.
    if ! ${pkgs.procps}/bin/pgrep -u "$(${pkgs.coreutils}/bin/id -u)" -x fortitray >/dev/null 2>&1; then
      ${pkgs.util-linux}/bin/setsid -f ${fctTray}/bin/forticlient-tray >/dev/null 2>&1
    fi
    exec /opt/forticlient/gui/FortiClient "$@"
  '';

  fctDesktop = pkgs.makeDesktopItem {
    name = "forticlient-vpn";
    desktopName = "FortiClient VPN";
    genericName = "VPN Client";
    comment = "Fortinet FortiClient VPN";
    exec = "${fctGui}/bin/forticlient-gui %u";
    icon = "forticlient";
    terminal = false;
    type = "Application";
    categories = [ "Network" "Security" ];
    startupWMClass = "FortiClient";
  };

  fctUrlDesktop = pkgs.makeDesktopItem {
    name = "forticlient-url-handler";
    desktopName = "FortiClient URL Handler";
    exec = "${fctGui}/bin/forticlient-gui %u";
    noDisplay = true;
    mimeTypes = [
      "x-scheme-handler/fabricagent"
      "x-scheme-handler/forticlient"
    ];
  };
in
{
  options.services.forticlient-vpn = {
    enable = lib.mkEnableOption "Fortinet FortiClient VPN daemon, GUI, and CLI";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = ''
        The forticlient-vpn package unpacked from the official .deb.
        Override with `.override { version = "..."; hash = "..."; }` to track
        a different release.
      '';
    };

    extraLibraries = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.libappindicator-gtk2 ]";
      description = "Extra shared libraries exposed to FortiClient binaries via nix-ld.";
    };

    trayAutostart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Autostart the FortiClient system tray (`fortitray`) on graphical login.";
    };

    enableSamlUrlHandler = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Register `fabricagent://` and `forticlient://` URL scheme handlers and
        provide `/usr/bin/xdg-open` (which `fortitray` invokes by absolute path)
        for browser-based SAML SSO flows.
      '';
    };

    gnomeKeyring = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Enable `gnome-keyring` for FortiClient's credential keystore.
          Leave disabled on KDE Plasma if KWallet already provides Secret Service.
        '';
      };

      pamServices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "login" ];
        example = [ "login" "sddm" ];
        description = "PAM services configured to unlock `gnome-keyring` on login.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
        message = "services.forticlient-vpn is only supported on x86_64-linux.";
      }
    ];

    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = baseLibraries ++ cfg.extraLibraries;

    # Provide setuid pkexec and /usr/bin/pkexec so the GUI's Settings padlock
    # (`/usr/bin/pkexec /opt/forticlient/unlock-gui.sh`) can authenticate.
    security.polkit.enablePkexecWrapper = lib.mkDefault true;

    # Ensure runtime directories exist (plus /usr/bin symlinks for hardcoded paths).
    # FortiClient's daemons enforce mode 0751 on /run/forticlient and
    # /var/log/forticlient; if tmpfiles resets /run/forticlient to 0755 on
    # rebuild, FortiClient deletes and recreates it, wiping live IPC sockets
    # and service_port.
    systemd.tmpfiles.rules = [
      "d /etc/forticlient 0755 root root - -"
      "d /var/lib/forticlient 0755 root root - -"
      "d /var/log/forticlient 0751 root root - -"
      "d /run/forticlient 0751 root root - -"
      "L+ /usr/bin/pkexec - - - - /run/wrappers/bin/pkexec"
    ] ++ lib.optional cfg.enableSamlUrlHandler
      "L+ /usr/bin/xdg-open - - - - /run/current-system/sw/bin/xdg-open";

    # Materialize /opt/forticlient as a writable directory and refresh it
    # automatically whenever the underlying Nix package changes, while
    # preserving runtime data and /var/lib/forticlient/config.db.
    system.activationScripts.forticlient-vpn = lib.stringAfter [ "etc" "usrbinenv" ] ''
      ${pkgs.coreutils}/bin/install -d -m 0755 \
        /opt/forticlient \
        /etc/forticlient \
        /var/lib/forticlient
      ${pkgs.coreutils}/bin/install -d -m 0751 \
        /var/log/forticlient \
        /run/forticlient

      stamp="/opt/forticlient/.nix-package"
      if [ ! -f "$stamp" ] || [ "$(${pkgs.coreutils}/bin/cat "$stamp")" != "${cfg.package}" ]; then
        ${pkgs.coreutils}/bin/cp -a --remove-destination --no-preserve=ownership \
          "${cfg.package}/opt/forticlient/." /opt/forticlient/
        ${pkgs.coreutils}/bin/chmod -R u+w /opt/forticlient
        ${pkgs.coreutils}/bin/chmod 0600 /opt/forticlient/.config.db.init
        printf '%s\n' "${cfg.package}" > "$stamp"
      fi

      if [ ! -f /var/lib/forticlient/config.db ]; then
        ${pkgs.coreutils}/bin/install -m 0600 \
          "${cfg.package}/opt/forticlient/.config.db.init" \
          /var/lib/forticlient/config.db
      fi
    '';

    systemd.services.forticlient = {
      description = "FortiClient VPN Scheduler (fctsched)";
      wantedBy = [ "multi-user.target" ];
      requires = [ "dbus.service" ];
      after = [ "dbus.service" "network.target" ];
      # Avoid dropping active VPN tunnels or hanging interactive rebuilds;
      # restart manually with `sudo systemctl restart forticlient` after upgrades.
      restartIfChanged = false;
      stopIfChanged = false;
      serviceConfig = {
        Type = "simple";
        ExecStart = "/opt/forticlient/fctsched";
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
        Restart = "always";
        RestartSec = 5;
        KillMode = "mixed";
      };
      environment = {
        NIX_LD = "${nixLdLib}/ld.so";
        NIX_LD_LIBRARY_PATH = nixLdLib;
      };
      path = with pkgs; [
        bash
        coreutils
        gawk
        gnugrep
        gzip
        iproute2
        iptables
        kmod
        networkmanager
        nssTools
        procps
        util-linux
      ];
    };

    xdg.mime.defaultApplications = lib.mkIf cfg.enableSamlUrlHandler {
      "x-scheme-handler/fabricagent" = lib.mkDefault "forticlient-url-handler.desktop";
      "x-scheme-handler/forticlient" = lib.mkDefault "forticlient-url-handler.desktop";
    };

    services.gnome.gnome-keyring.enable = lib.mkIf cfg.gnomeKeyring.enable true;
    security.pam.services = lib.mkIf cfg.gnomeKeyring.enable
      (lib.genAttrs cfg.gnomeKeyring.pamServices (_: { enableGnomeKeyring = true; }));

    environment.systemPackages = [
      cfg.package
      fctCli
      fctVpn
      fctGui
      fctTray
      fctDesktop
    ]
    ++ lib.optional cfg.enableSamlUrlHandler fctUrlDesktop
    ++ lib.optional cfg.gnomeKeyring.enable pkgs.gnome-keyring;

    environment.etc = lib.mkIf cfg.trayAutostart {
      "xdg/autostart/forticlient-tray.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=FortiClient Tray
        Exec=${fctTray}/bin/forticlient-tray
        X-GNOME-Autostart-enabled=true
        NoDisplay=true
      '';
    };
  };
}
