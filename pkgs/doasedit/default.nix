{
  lib,
  stdenvNoCC,
  fetchFromGitea,

  diffutils,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "doasedit";
  version = "1.0.9";

  preferLocalBuild = true;

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "TotallyLeGIT";
    repo = finalAttrs.pname;
    tag = finalAttrs.version;
    hash = "sha256-gXwAgchcjp+bq9TC0SavmXOkzpJnqTC9InZIREs9fSo=";
  };

  buildInputs = [ diffutils ];

  installPhase = ''
    install -Dm755 ${finalAttrs.pname} -t $out/bin
    install -Dm644 ${finalAttrs.pname}.1 -t $out/share/man/man1
    install -Dm444 LICENSE -t $out/share/licenses/${finalAttrs.pname}
  '';

  meta = {
    description = "Edit files as root using an unprivileged editor";
    changelog = "https://codeberg.org/TotallyLeGIT/doasedit/src/branch/main/CHANGELOG.md";
    mainProgram = finalAttrs.pname;
    licenses = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
