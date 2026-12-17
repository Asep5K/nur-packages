# momoisay/default.nix
{
  lib,
  stdenv,
  fetchFromGitHub,
  ncurses,
  ...
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "momoisay";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "Mon4sm";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-UVMrpENpcPK5a2mFCUJAogk/pjG0V7jdkEEYNyX6jFU=";
  };

  buildInputs = [ ncurses ];

  installPhase = ''
    runHook preInstall
    install -Dm755 momoisay $out/bin/momoisay
    runHook postInstall
  '';

  meta = with lib; {
    description = "Momoi Saiba ASCII art in your terminal";
    homepage = "https://github.com/Mon4sm/momoisay";
    license = licenses.gpl3;
  };

})
