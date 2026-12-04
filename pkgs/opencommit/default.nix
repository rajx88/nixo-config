{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  nodejs_24,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "opencommit";
  version = "4.0.0";

  # Vendor this instead of using nixpkgs: nixpkgs is still on 3.3.12, and
  # r-ryantm's 4.0.0 bump fails because the new unit tests shell out to `git`,
  # which the nixpkgs check environment does not provide. This intentionally
  # shadows pkgs.opencommit while nixpkgs lags.
  #
  # The npm tarball ships both out/cli.cjs and out/tiktoken_bg.wasm, so this
  # stays a single-hash fetchurl that pkgs/update.sh can maintain. The GitHub
  # tag omits the wasm, and building from source would add an npmDepsHash to
  # regenerate on every release.
  src = fetchurl {
    url = "https://registry.npmjs.org/opencommit/-/opencommit-${finalAttrs.version}.tgz";
    hash = "sha256-iBncPrRRYZHONPEc2HdM9ziOX063SkNlVwI8CDY9w4c=";
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  dontBuild = true;
  dontStrip = true;

  sourceRoot = "package";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/node_modules/opencommit $out/bin
    cp -r . $out/lib/node_modules/opencommit

    makeWrapper ${lib.getExe nodejs_24} $out/bin/oco \
      --add-flags "$out/lib/node_modules/opencommit/out/cli.cjs"
    ln -s oco $out/bin/opencommit
    runHook postInstall
  '';

  meta = {
    description = "Generate git commit messages with an LLM";
    homepage = "https://github.com/di-sukharev/opencommit";
    license = lib.licenses.mit;
    mainProgram = "oco";
    platforms = [ "x86_64-linux" ];
  };
})
