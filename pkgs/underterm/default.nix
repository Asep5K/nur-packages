{
  lib,
  stdenv,
  fetchFromGitHub,

  # nativeBuildInputs
  python3,
  wayland-scanner,
  pkg-config,
  ncurses,

  # buildInputs
  enableWayland ? true,
  freetype,
  wayland,
  wayland-protocols,
  zlib,
  libxkbcommon,
  libpng,
  harfbuzz,
  pixman,
  fontconfig,
  xorgproto,

  enableX11 ? true,
  imlib2,
  libx11,
  libxft,
  libxext,
  libxcb,
}:
assert enableWayland || enableX11;
stdenv.mkDerivation (finalAttrs: {
  pname = "underterm";
  version = "1.3.6";

  src = fetchFromGitHub {
    owner = "tarilka0gg";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-8qm6HjY/2cJYBB8hoo0rjYovUbJ6FBp5y2PCA0FrGNs=";
  };

  nativeBuildInputs = [
    pkg-config
    ncurses
  ]
  ++ lib.optionals enableWayland [
    wayland-scanner
    python3
  ];

  buildInputs = [
    fontconfig
    freetype
    libpng
    zlib
    harfbuzz
  ]
  ++ lib.optionals enableWayland [
    wayland
    wayland-protocols
    libxkbcommon
    pixman
    xorgproto
  ]
  ++ lib.optionals enableX11 [
    imlib2
    libx11.dev
    libxft.dev
    libxext.dev
    libxcb.dev
  ];

  buildFlags = lib.optional enableWayland "wayland" ++ lib.optional enableX11 "x11";

  makeFlags = [
    "PREFIX=$(out)"
    "TERMINFO=$(out)/share/terminfo"
  ]
  ++ lib.optional enableWayland "WLPROTODIR=${lib.getLib wayland-protocols}";

  postInstall =
    lib.optionalString (!enableWayland && enableX11) ''
      substituteInPlace $out/share/applications/underterm.desktop \
        --replace-fail 'Exec=underterm' 'Exec=underterm-x11'
    ''
    + lib.optionalString (enableWayland && enableX11) ''
      cp $out/share/applications/underterm.desktop $out/share/applications/underterm-x11.desktop
      substituteInPlace $out/share/applications/underterm-x11.desktop \
        --replace-fail 'Name=underterm' 'Name=underterm (X11)' \
        --replace-fail 'Exec=underterm' 'Exec=underterm-x11'
    '';

  meta = {
    description = "light terminal for Wayland and X11 with kitty graphics";
    homepage = "https://github.com/tarilka0gg/underterm";
    license = lib.licenses.mit;
    mainProgram = if enableWayland then "underterm" else "underterm-x11";
    platforms = lib.platforms.linux;
  };
})
