{
  lib,
  stdenv,
  fetchurl,
  alsa-lib,
  asar,
  at-spi2-atk,
  at-spi2-core,
  atk,
  autoPatchelfHook,
  cairo,
  copyDesktopItems,
  cups,
  dbus,
  expat,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  makeDesktopItem,
  makeShellWrapper,
  nspr,
  nss,
  pango,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wrapGAppsHook3,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "antigravity";
  version = "2.43.1";

  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-hub/${finalAttrs.version}-${finalAttrs.passthru.buildId}/linux-x64/Antigravity.tar.gz";
    hash = "sha256-Ku1ZvFvoxQ32s7dQC6ebhz3M132AhgbofOVPGXHM5Eo=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    asar
    autoPatchelfHook
    copyDesktopItems
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    glib
    gsettings-desktop-schemas
    gtk3
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
    zlib
  ];

  # Libraries loaded via dlopen() at runtime
  runtimeDependencies = map lib.getLib [
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    pipewire
    vulkan-loader
  ];

  # Bundled ANGLE/Vulkan libraries dlopen() system GL/Vulkan libraries
  appendRunpaths = [
    "${lib.getLib libGL}/lib"
    "${lib.getLib libglvnd}/lib"
    "${lib.getLib vulkan-loader}/lib"
  ];

  # Wrapper is created in postFixup so we can add shell-expanded flags
  dontWrapGApps = true;

  desktopItems = [
    (makeDesktopItem {
      name = "antigravity";
      desktopName = "Google Antigravity";
      comment = "Next-generation agentic IDE";
      exec = "antigravity %U";
      icon = "antigravity";
      categories = [
        "Development"
        "IDE"
      ];
      mimeTypes = [ "x-scheme-handler/antigravity" ];
      startupNotify = true;
      startupWMClass = "antigravity-app";
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/antigravity
    cp -r . $out/share/antigravity

    asar extract-file resources/app.asar icon.png
    install -Dm644 icon.png $out/share/icons/hicolor/512x512/apps/antigravity.png
    install -Dm644 icon.png $out/share/pixmaps/antigravity.png

    runHook postInstall
  '';

  postFixup = ''
    makeShellWrapper $out/share/antigravity/antigravity-app $out/bin/antigravity \
      "''${gappsWrapperArgs[@]}" \
      --set-default ALSA_PLUGIN_DIR "${pipewire}/lib/alsa-lib" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"
  '';

  passthru = {
    buildId = "4643048328658944";
  };

  meta = {
    description = "Google Antigravity agentic development environment";
    homepage = "https://antigravity.google";
    changelog = "https://antigravity.google/changelog";
    downloadPage = "https://antigravity.google/download";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "antigravity";
  };
})
