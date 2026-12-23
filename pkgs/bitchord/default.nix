{
  lib,
  stdenvNoCC,
  fetchurl,

  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,

  libGL,

  glib,
  nspr,
  nss,
  at-spi2-atk,
  cups, # .lib
  dbus, # .lib
  cairo,
  gtk3,
  pango,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libgbm,
  expat,
  libxcb,
  libxkbcommon,
  systemdLibs,
  alsa-lib,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  preferLocalBuild = true;
  pname = "bitchord";
  version = "1.12.0";

  src = fetchurl {
    url = "https://github.com/TeamBitChord/BitChord-PC/releases/download/v${finalAttrs.version}/BitChord-${finalAttrs.version}-linux-amd64.deb";
    hash = "sha256-4lwnMR72sVyoUbhxFNOGLbsKsBs8cmy4TV0Dd51bcWY=";
  };

  runtimeDependencies = [ libGL ];

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    nspr
    nss
    at-spi2-atk
    cups.lib
    dbus.lib
    cairo
    gtk3
    pango
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libgbm
    expat
    libxcb
    libxkbcommon
    systemdLibs
    alsa-lib
  ];

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/{bin,share/pixmaps}

    cp -a {opt,usr/.} $out
    ln -s $out/opt/BitChord/${finalAttrs.pname} $out/bin/${finalAttrs.pname}
    cp usr/share/icons/hicolor/1024x1024/apps/${finalAttrs.pname}.png $out/share/pixmaps/${finalAttrs.pname}.png
    rm -rf $out/share/icons

    runHook postInstall
  '';

  postFixup = ''
    substituteInPlace $out/share/applications/${finalAttrs.pname}.desktop \
      --replace-fail /opt/BitChord/${finalAttrs.pname} ${finalAttrs.pname}
  '';

  meta = {
    description = "modern YouTube music client with clean aesthetics";
    homepage = "https://github.com/TeamBitChord/BitChord-PC/";
    license = lib.licenses.gpl3;
    mainProgram = "bitchord";
    platforms = [ "x86_64-linux" ];
  };
})
