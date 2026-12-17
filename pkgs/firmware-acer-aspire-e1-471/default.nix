{
  lib,
  fetchurl,
  stdenvNoCC,
  ...
}:
let
  rev = "a1ebb5ad7eae3caca60b8b3db5792cf43339ba58";
  baseUrl = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain";

  files = {
    "rtl_nic/rtl8411-1.fw" = "sha256-5moxg3h8gJh+HjbJ99Syw81dl2ZAuD9GJwL5FP68Szg=";
    "brcm/bcm43xx-0.fw" = "sha256-JGaMcC5yPSscrr2gR+6XXOFtft8jeIvER9wSvK8kaw8=";
    "brcm/bcm43xx_hdr-0.fw" = "sha256-SqorpimD1ktl81GQjFkGKop8mRANGQkEwOeA18MPDdA=";
  };
  fetchFw =
    path: hash:
    fetchurl {
      name = baseNameOf path;
      url = "${baseUrl}/${path}?id=${rev}";
      inherit hash;
    };

in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "firmware-acer-aspire-e1-471";
  version = "20261124";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    ${lib.concatStrings (
      lib.mapAttrsToList (path: hash: ''
        install -Dm444 ${fetchFw path hash} $out/lib/firmware/${path}
      '') files
    )}
    runHook postInstall'';

  dontFixup = true;

  meta = {
    description = "Minimal linux-firmware subset for Acer Aspire E1-471";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.linux;
    priority = 6; # give precedence to kernel firmware
    sourceProvenance = with lib.sourceTypes; [ binaryFirmware ];
  };
})
