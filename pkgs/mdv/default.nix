{
  lib,
  rustPlatform,
  fetchFromGitHub,

  pkg-config,
  oniguruma,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdv";
  version = "6.1.1";

  src = fetchFromGitHub {
    owner = "WhoSowSee";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-wBySaxHIxiQQ3gkOie6PvFsPmBQkHAURRUwb+TCZwqo=";
  };

  cargoHash = "sha256-PKC5WmCYgbRfKQp5R6zQ6JdrKOAuU4N0K0E3wrCqT7o=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ oniguruma ];
  doCheck = false;

  meta = {
    description = "Terminal Markdown Viewer";
    homepage = "https://whosowsee.github.io/mdv/";
    changelog = "https://github.com/WhoSowSee/mdv/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = finalAttrs.pname;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
