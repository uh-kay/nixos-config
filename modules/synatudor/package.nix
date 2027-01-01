# Reverse-engineered libfprint TOD driver for Synaptics Tudor (06cb:00be)
# fingerprint sensors, built from Popax21/synaTudor and Lenovo's proprietary
# Windows driver package (`r19fp02w.exe`).
{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  bash,
  innoextract,
  perl,
  openssl,
  libusb1,
  libcap,
  libseccomp,
  glib,
  dbus,
  json-glib,
  gusb,
  systemd,
  libfprint-tod,
  rev ? "31dfdb06107fd1c35c9f9ceae72617e98eccc43a",
  srcHash ? "sha256-/Uh9O2NahVcFg+lk5DkodECOTIyZZwcPs7OKOepagoQ=",
  # Upstream downloads this installer during build via wget; fetch it here so
  # the Nix sandbox build remains pure and offline.
  firmware ? fetchurl {
    urls = [
      "https://download.lenovo.com/pccbbs/mobiles/r19fp02w.exe"
      "https://web.archive.org/web/2id_/https://download.lenovo.com/pccbbs/mobiles/r19fp02w.exe"
    ];
    hash = "sha256-CfBurJRksBhsGxyN7Xlppik3Lh14nPxsi9d3xydbaY8=";
  },
}:

stdenv.mkDerivation {
  pname = "synatudor-tod";
  version = "1.0.0-unstable-2025-06-17";

  src = fetchFromGitHub {
    owner = "Popax21";
    repo = "synaTudor";
    inherit rev;
    hash = srcHash;
  };

  patches = [
    # PR #75: Implement WdfUsbTargetPipeAbortSynchronously so cancelled captures
    # (0x800703e3) abort pending USB interrupt reads instead of causing
    # LIBUSB_TRANSFER_ERROR / 0x80098036 and SIGABRT on the next enroll/verify.
    (fetchpatch {
      name = "synatudor-usb-pipe-abort-synchronously.patch";
      url = "https://github.com/Popax21/synaTudor/commit/84f120329009382c9238754efe20d75ce6b5ba34.patch";
      hash = "sha256-sxhrli6/97sjuhNLztrqZKX17poAtrtxE6im1LVldeY=";
    })
    # PR #80: Allow restart_syscall in the seccomp sandbox (fixes SIGSYS crashes
    # on glibc >= 2.44 when libusb's ppoll is interrupted).
    (fetchpatch {
      name = "synatudor-seccomp-allow-restart-syscall.patch";
      url = "https://github.com/Popax21/synaTudor/commit/4e3c8d9501630d06eb6fb85512a6076a76e60bcc.patch";
      hash = "sha256-QJd+sE5PG2IUnFYkWYd6ZMmhmItk9K/q7uJNaTDDvAQ=";
    })
    # PR #80: Re-arm verify on recoverable capture aborts (0x800703e3) instead of
    # killing tudor_host with SIGABRT.
    (fetchpatch {
      name = "synatudor-rearm-verify-on-capture-abort.patch";
      url = "https://github.com/Popax21/synaTudor/commit/b0b74c45d95d2d1b2f9211da21442824ee6f6a3b.patch";
      hash = "sha256-RAMFSCqGMYSZHdR/IAtdIo833qPXsVck7TBmUeRxqGY=";
    })
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    bash
    innoextract
    perl
  ];

  buildInputs = [
    openssl
    libusb1
    libcap
    libseccomp
    glib
    dbus
    json-glib
    gusb
    systemd
    libfprint-tod
  ];

  # libfprint-2-tod-1.pc omits the parent include dir needed to resolve fp-image.h.
  env.NIX_CFLAGS_COMPILE = "-I${libfprint-tod}/include/libfprint-2";

  postPatch = ''
    substituteInPlace libtudor/download_driver.sh \
      --replace-fail 'wget https://download.lenovo.com/pccbbs/mobiles/r19fp02w.exe -O "$INSTALLER"' \
                     'cp ${firmware} "$INSTALLER"'

    substituteInPlace meson.build \
      --replace-fail "INSTALL_DIR = '/sbin/tudor'" "INSTALL_DIR = 'libexec/tudor'"

    # tudor_host bind-mounts and pivot_roots into its install directory at runtime.
    substituteInPlace tudor-host/src/sandbox.c \
      --replace-fail '"/sbin/tudor"' "\"$out/libexec/tudor\""

    substituteInPlace tudor-host-launcher/net.reactivated.TudorHostLauncher.service.in \
      --replace-fail 'Exec=@INSTALL_DIR@/tudor_host_launcher' \
                     "Exec=$out/libexec/tudor/tudor_host_launcher"

    substituteInPlace tudor-host-launcher/meson.build \
      --replace-fail "install_dir: '/usr/lib/systemd/system/'" \
                     "install_dir: 'lib/systemd/system'" \
      --replace-fail "install_dir: dbus_dep.get_variable(pkgconfig: 'datadir') / 'dbus-1/system.d'" \
                     "install_dir: 'share/dbus-1/system.d'" \
      --replace-fail "install_dir: dbus_dep.get_variable(pkgconfig: 'system_bus_services_dir')" \
                     "install_dir: 'share/dbus-1/system-services'"

    substituteInPlace libfprint-tod/meson.build \
      --replace-fail "dependencies: [libfprint_tod_dep, libusb_dep, gusb_dep, json_glib_dep]," \
                     "dependencies: [libfprint_tod_dep, libusb_dep, gusb_dep, json_glib_dep, dependency('gio-unix-2.0')]," \
      --replace-fail "install_dir: libfprint_tod_dep.get_variable(pkgconfig: 'tod_driversdir')" \
                     "install_dir: 'lib/libfprint-2/tod-1'" \
      --replace-fail "install_dir: udev_dep.get_variable(pkgconfig: 'udevdir')," \
                     "install_dir: 'lib/udev/rules.d',"
  '';

  # Upstream's unit hardcodes /sbin/tudor and PrivateDevices=true; the NixOS
  # module defines a properly configured systemd service instead.
  postInstall = ''
    rm -rf "$out/lib/systemd"
  '';

  dontStrip = true;

  passthru.driverPath = "/lib/libfprint-2/tod-1";

  meta = {
    description = "Reverse-engineered Synaptics Tudor (06cb:00be) fingerprint TOD driver";
    homepage = "https://github.com/Popax21/synaTudor";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
