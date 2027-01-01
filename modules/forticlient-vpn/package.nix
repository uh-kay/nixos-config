# Fortinet FortiClient VPN (free VPN-only edition) unpacked from the official .deb.
#
# Binaries under /opt/forticlient are intentionally kept byte-for-byte unmodified
# (no patchelf or stripping) because FortiClient ships a signed `exe.manifest`
# containing SHA-256 hashes of its executables. At runtime, the NixOS module runs
# them via nix-ld.
{ lib
, stdenvNoCC
, fetchurl
, dpkg
, gnutar
, xz
, version ? "7.4.3.5411"
, url ? "https://filestore.fortinet.com/forticlient/downloads/forticlient_vpn_${version}_amd64.deb"
, hash ? "sha256-0sA2bey/C5B/vw2TBrisC3BdLZy063uUauBs5TiNTlo="
}:

stdenvNoCC.mkDerivation {
  pname = "forticlient-vpn";
  inherit version;

  src = fetchurl {
    inherit url hash;
  };

  nativeBuildInputs = [
    dpkg
    gnutar
    xz
  ];

  # Avoid `dpkg-deb -x` because it invokes `tar -p`, which fails as a non-root
  # Nix builder when restoring the setuid bit on Electron's `chrome-sandbox`.
  unpackPhase = ''
    runHook preUnpack
    mkdir pkg
    dpkg-deb --fsys-tarfile "$src" | tar -x -C pkg --no-same-owner
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt" "$out/share"
    cp -a pkg/opt/forticlient "$out/opt/forticlient"

    if [ -d pkg/usr/share/icons ]; then
      cp -a pkg/usr/share/icons "$out/share/icons"
    fi

    if [ -d pkg/usr/share/polkit-1 ]; then
      cp -a pkg/usr/share/polkit-1 "$out/share/polkit-1"
    fi

    if [ -d pkg/usr/share/doc/forticlient ]; then
      mkdir -p "$out/share/doc"
      cp -a pkg/usr/share/doc/forticlient "$out/share/doc/forticlient"
    fi

    runHook postInstall
  '';

  # Keep upstream binaries pristine to preserve exe.manifest integrity checks.
  dontStrip = true;
  dontPatchELF = true;
  dontFixup = true;

  meta = {
    description = "Fortinet FortiClient VPN client (free VPN-only edition)";
    homepage = "https://www.fortinet.com/support/product-downloads";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
