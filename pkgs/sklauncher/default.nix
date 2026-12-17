{
  lib,
  fetchurl,
  stdenvNoCC,
  dpkg,
  autoPatchelfHook,
  glib,
  nspr,
  nss,
  at-spi2-atk,
  cups,
  dbus,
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
  glibc,
  libGL,
  libX11,
  libXext,
  libXcursor,
  libXrandr,
  libXxf86vm,
  libXi,
  libpulseaudio,
  openal,
  glfw,
  writeText,
  bubblewrap,
  writeShellScript,
  ...
}:
let
  hosts = writeText "sklauncher-hosts" ''
    127.0.0.1 localhost
    ::1 localhost
    0.0.0.0 updates.skmedix.pl
    0.0.0.0 meta.skmedix.pl
  '';
  mcLibs = [
    libGL
    libX11
    libXext
    libXcursor
    libXrandr
    libXxf86vm
    libXi
    libpulseaudio
    alsa-lib
    openal
    glfw
  ];

  wrapper = writeShellScript "sklauncher-wrapper" ''
    SKLAUNCHER_HOME="$HOME/.sklauncher"
    XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    [ ! -d "$SKLAUNCHER_HOME" ] && mkdir -p "$SKLAUNCHER_HOME"

    exec ${bubblewrap}/bin/bwrap \
      --bind "$SKLAUNCHER_HOME" "$SKLAUNCHER_HOME" \
      --ro-bind-try "$XDG_RUNTIME_DIR" "$XDG_RUNTIME_DIR" \
      --ro-bind-try /run/dbus /run/dbus \
      --ro-bind /etc/resolv.conf /etc/resolv.conf \
      --ro-bind /nix/store /nix/store \
      --ro-bind-try /etc/ssl/ /etc/ssl \
      --ro-bind-try /etc/fonts /etc/fonts \
      --ro-bind-try /etc/alsa /etc/alsa \
      --ro-bind ${hosts} /etc/hosts \
      --ro-bind-try /run/current-system/sw/bin /run/current-system/sw/bin \
      --ro-bind-try /run/opengl-driver/lib /run/opengl-driver/lib \
      --ro-bind-try /tmp/.X11-unix /tmp/.X11-unix \
      --setenv LD_LIBRARY_PATH "${lib.makeLibraryPath mcLibs}:/run/opengl-driver/lib:$LD_LIBRARY_PATH" \
      --ro-bind /etc/static /etc/static \
      --ro-bind /etc/profiles /etc/profiles \
      --ro-bind-try /sys /sys \
      --dev /dev \
      --dev-bind-try /dev/dri /dev/dri \
      --dev-bind-try /dev/snd /dev/snd \
      --proc /proc \
      --unshare-pid \
      @app@/sklauncher "$@"
  '';
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "sklauncher";
  version = "4.0.59";

  src = fetchurl {
    url = "https://github.com/sklauncher/binaries/releases/download/v${finalAttrs.version}/sklauncher_${finalAttrs.version}_amd64.deb";
    hash = "sha256-NfZbJo05vShbep7hqKg7qwQ45ZNkIoNwbYp5em4Hv/o=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    glib
    nspr
    nss
    at-spi2-atk
    cups
    dbus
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
    glibc
  ];
  unpackCmd = "dpkg-deb -x $curSrc .";
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/share
    cp -r opt/SKlauncher $out/opt/
    cp -r usr/share/* $out/share/

    install -Dm755 ${wrapper} $out/bin/sklauncher
    substituteInPlace $out/bin/sklauncher --subst-var-by app $out/opt/SKlauncher

    substituteInPlace $out/share/applications/pl.skmedix.sklauncher.desktop --replace-quiet /opt/SKlauncher/sklauncher $out/bin/sklauncher

    runHook postInstall
  '';

  meta = with lib; {
    description = "Secure and modern Minecraft Launcher";
    homepage = "https://skmedix.pl";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = finalAttrs.pname;
  };
})
