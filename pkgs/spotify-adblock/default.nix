{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeDesktopItem,
  copyDesktopItems,
  ...
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "spotify-adblock";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "abba23";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-R1xM/a+EzFd3I94EVCphbW+M114x6CtIeCOi9Fd9tpc=";
  };

  cargoHash = "sha256-gxGetdqaoJa/ZF1VnW6UXJyJfLBGZxZnyKpT/Qk/8Og=";

  nativeBuildInputs = [ copyDesktopItems ];

  postPatch = ''
    substituteInPlace src/config.rs \
      --replace-fail 'const GLOBAL_CONFIG_DIR: &str = "/etc";' \
        'const GLOBAL_CONFIG_DIR: &str = "${placeholder "out"}/etc";'
  '';

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      desktopName = "Spotify (adblock)";
      genericName = "Music Player";
      icon = "spotify-client";
      tryExec = "spotify";
      exec = "env LD_PRELOAD=@SO@ spotify %U";
      terminal = false;
      mimeTypes = [ "x-scheme-handler/spotify" ];
      categories = [
        "Audio"
        "Music"
        "Player"
        "AudioVideo"
      ];
      startupWMClass = "spotify";
    })
  ];

  postInstall = ''
    mv $out/lib/libspotifyadblock.so $out/lib/spotify-adblock.so
    install -Dm 444 config.toml $out/etc/spotify-adblock/config.toml
  '';

  postFixup = ''
    substituteInPlace $out/share/applications/spotify-adblock.desktop  --subst-var-by SO $out/lib/spotify-adblock.so
  '';

  meta = {
    description = "Adblocker for Spotify";
    homepage = "https://github.com/abba23/spotify-adblock";
    changelog = "https://github.com/abba23/spotify-adblock/releases";
    license = lib.licenses.gpl3;
    platforms = [ "x86_64-linux" ];
  };
})
