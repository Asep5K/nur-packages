{
  lib,
  fetchurl,
  stdenvNoCC,
  dpkg,
  autoPatchelfHook,
  ...
}:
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
  unpackCmd = "dpkg-deb -x $curSrc .";

  installPhase = ''
    runHook preInstall
    runHook postInstall
  '';

  meta = with lib; {
    description = "Secure and modern Minecraft Launcher";
    homepage = "https://skmedix.pl";
    license = licenses.gpl3;
    mainProgram = finalAttrs.pname;
  };
})
