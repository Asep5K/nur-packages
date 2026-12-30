# src: https://github.com/grapedjuice/ytm-rs/blob/ba82fbd2ccc08613049382d6fd383344801fe2ad/linux/package.nix
{
  lib,
  wrapGAppsHook3,
  autoPatchelfHook,
  stdenvNoCC,
  fetchurl,

  libgcc,
  webkitgtk_4_1,
  gtk3,
  gdk-pixbuf,
  cairo,
  libsoup_3,
  glib,
  dbus,
  alsa-lib,
  glib-networking,
  libxkbcommon,
  gst_all_1,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  preferLocalBuild = true;
  pname = "ytm-rs";
  version = "0.5.2";

  src = fetchurl {
    url = "https://github.com/grapedjuice/aeri/releases/download/v${finalAttrs.version}/aeri-${finalAttrs.version}-1-x86_64.pkg.tar.zst";
    hash = "sha256-KWpsLipkkiNO2zyivKlLGFVbrbSPvNHjXj9Edb0PImM=";
  };
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    libgcc.lib
    webkitgtk_4_1
    gtk3
    gdk-pixbuf
    cairo
    libsoup_3
    glib
    dbus.lib
    alsa-lib
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
  ];

  installPhase = ''
    runHook preInstall
    cp -a . $out
    runHook postInstall
  '';

  postInstall = ''
    echo "Installed via Nix. Update through your flake/NUR instead." > $out/lib/ytm-rs/pacman.txt
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix GIO_EXTRA_MODULES : "${lib.getLib glib-networking}/lib/gio/modules"
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libxkbcommon ]}"
    )
  '';

  meta = {
    description = "Aeri, a native YouTube Music client";
    homepage = "https://github.com/grapedjuice/ytm-rs";
    license = lib.licenses.gpl3Only;
    mainProgram = finalAttrs.pname;
    platforms = [ "x86_64-linux" ];
  };
})
