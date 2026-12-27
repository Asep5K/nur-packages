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
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  preferLocalBuild = true;
  pname = "ytm-rs";
  version = "0.5.1";

  src = fetchurl {
    url = "https://github.com/grapedjuice/ytm-rs/releases/download/v${finalAttrs.version}/aeri-${finalAttrs.version}-1-x86_64.pkg.tar.zst";
    hash = "sha256-2uVhwr6q1NszP+1/1qyfCDG9rJYIyejXWuLgOSp7gHA=";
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
