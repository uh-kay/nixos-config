# NixOS module for the Synaptics Tudor (06cb:00be) fingerprint sensor using
# Popax21/synaTudor as a libfprint-tod driver.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.synatudor;
in
{
  options.services.synatudor = {
    enable = lib.mkEnableOption ''
      the reverse-engineered synaTudor driver for the Synaptics Tudor 06cb:00be
      fingerprint sensor (experimental; runs Lenovo's proprietary Windows driver)
    '';

    firmware = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Optional local path to Lenovo's `r19fp02w.exe` installer (SHA1
        `7450e2f94957723533e41a364538c2c788d92956`) to use instead of fetching
        it during the build.
      '';
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix (
        lib.optionalAttrs (cfg.firmware != null) { firmware = cfg.firmware; }
      );
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "The synaTudor libfprint-tod driver package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
        message = "services.synatudor is only supported on x86_64-linux.";
      }
    ];

    # The shipped udev rule assigns GROUP="plugdev", which NixOS does not create.
    users.groups.plugdev = { };

    services.fprintd = {
      enable = true;
      tod = {
        enable = true;
        driver = cfg.package;
      };
    };

    services.udev.packages = [ cfg.package ];
    services.dbus.packages = [ cfg.package ];

    systemd.services.tudor-host-launcher = {
      description = "Tudor host launcher DBus service";
      serviceConfig = {
        Type = "dbus";
        BusName = "net.reactivated.TudorHostLauncher";
        ExecStart = "${cfg.package}/libexec/tudor/tudor_host_launcher";
        WorkingDirectory = "${cfg.package}/libexec/tudor";
        StateDirectory = "tudor";
        StateDirectoryMode = "0700";

        ProtectSystem = "strict";
        ProtectKernelTunables = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectKernelModules = true;
        PrivateTmp = true;
        RestrictRealtime = true;
        # PrivateDevices would hide /dev/bus/usb; allow only USB character devices.
        DevicePolicy = "closed";
        DeviceAllow = [ "char-usb_device rw" ];
      };
    };

    # After resume the running host cannot capture; stopping it before sleep lets
    # D-Bus activate a fresh instance on wake.
    systemd.services.tudor-host-sleep = {
      description = "Stop the Tudor host before sleep";
      wantedBy = [ "sleep.target" ];
      before = [ "sleep.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${config.systemd.package}/bin/systemctl stop fprintd.service tudor-host-launcher.service";
      };
    };
  };
}
