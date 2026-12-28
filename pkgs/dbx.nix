{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  cairo,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gtk3,
  libappindicator-gtk3,
  libayatana-appindicator,
  libsoup_3,
  wayland,
  webkitgtk_4_1,
}:

let
  runtimeLibs = [
    libappindicator-gtk3
    libayatana-appindicator
  ];
in
stdenv.mkDerivation rec {
  pname = "dbx";
  version = "0.6.85";

  src = fetchurl {
    url = "https://github.com/t8y2/dbx/releases/download/v${version}/DBX_${version}_amd64.deb";
    hash = "sha256-9hWVG4klRJqL3gksfRARVv0IT22LG96rNaF4uN9Ovm4=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    cairo
    dbus
    fontconfig
    gdk-pixbuf
    glib
    glib-networking
    gtk3
    libsoup_3
    stdenv.cc.cc.lib
    wayland
    webkitgtk_4_1
  ] ++ runtimeLibs;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/* $out/
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
    )
  '';

  meta = {
    description = "Open-source database management tool supporting 100+ databases";
    homepage = "https://github.com/t8y2/dbx";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "dbx";
  };
}
