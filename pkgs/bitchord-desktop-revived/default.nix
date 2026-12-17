{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  libGL,
  libx11,
  fontconfig,
  libgcc,
  alsa-lib,
  libpulseaudio,
  libxext,
  libxrender,
  libxtst,
  libxi,
  gtk3,
  makeDesktopItem,
  copyDesktopItems,
  libxxf86vm,
  glib,
  freetype,
  ...
}:
stdenvNoCC.mkDerivation (finalAttrs: {

  preferLocalBuild = true;

  pname = "bitchord-desktop-revived";
  version = "1.10.4";

  src = fetchurl {
    url = "https://github.com/Bntagaaa/BitChord-Desktop-Revived/releases/download/v${finalAttrs.version}/BitChord-${finalAttrs.version}-linux-amd64.deb";
    hash = "sha256-SynTdQAQuOkWIbL4IlSOTjCZayX/Cp2/qvclbIQFWFA=";
  };

  dontStrip = true;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
  ];

  buildInputs = [
    libGL
    libx11
    fontconfig
    libgcc.lib
    alsa-lib
    libxext
    libxrender
    libxtst
    libxi
    libxxf86vm
    gtk3
    glib
    freetype
    libpulseaudio
  ];
  unpackCmd = "dpkg-deb -x $curSrc .";
  sourceRoot = ".";

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      desktopName = "BitChord Desktop Revived";
      genericName = "Music Player";
      startupWMClass = "com-music-bitchord-desktop-MainKt";
      terminal = false;
      icon = finalAttrs.pname;
      exec = finalAttrs.pname;
      comment = "Community-maintained BitChord desktop music player";
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/${finalAttrs.pname} $out/bin
    cp -a opt/bitchord/. $out/opt/${finalAttrs.pname}

    install -Dm644 opt/bitchord/lib/BitChord.png $out/share/pixmaps/${finalAttrs.pname}.png

    makeWrapper  $out/opt/${finalAttrs.pname}/bin/BitChord $out/bin/${finalAttrs.pname} \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --run 'export MALLOC_ARENA_MAX="''${MALLOC_ARENA_MAX:-2}"' \
      --run '[ -n "''${NIRI_SOCKET:-}" ] && export _JAVA_AWT_WM_NONREPARENTING=1'

    rm -f $out/opt/${finalAttrs.pname}/lib/*BitChord*
    runHook postInstall
  '';

  meta = {
    description = "modern BitChord desktop app for Linux";
    homepage = "https://github.com/Bntagaaa/BitChord-Desktop-Revived";
    license = lib.licenses.gpl3Only; # https://github.com/Bntagaaa/BitChord-Desktop-Revived/blob/82827f955fd40f29faed41f15f8ab615899d37f3/packaging/aur/PKGBUILD#L9
    platforms = [ "x86_64-linux" ];
  };
})

# vi:nowrap
