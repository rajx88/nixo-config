{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "antigravity-cli";
  version = "1.5.23";

  # Antigravity CLI ("agy") publishes no GitHub releases. Google's GCS bucket
  # keeps a stable `latest` pointer and a per-version manifest.json that pins
  # the platform URLs and their sha512, so the URL stays content-addressed.
  # `pkgs/update.sh antigravity-cli` follows that manifest — see the section
  # there. The URL embeds a build id next to the semver, e.g.
  # `1.5.23-4790387785728000`, so it must be rewritten as a whole.
  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.23-4790387785728000/linux-x64/cli_linux_x64.tar.gz";
    hash = "sha512-zE458bReqBD/67BhbQ1BEgJGJCkHj8lb1wypRPbZhFxVsHwqdoEHsZRgqot83YPsaJTQUNQ+ulbc7jZBTKiDlw==";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;

  # Upstream's tarball ships the binary as `antigravity`, but the product's
  # CLI name (and the nixpkgs package's mainProgram) is `agy`.
  installPhase = ''
    runHook preInstall
    install -Dm755 antigravity $out/bin/agy
    runHook postInstall
  '';

  meta = {
    description = "Google's Go-based terminal user interface (TUI) agent client";
    homepage = "https://antigravity.google";
    changelog = "https://antigravity.google/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "agy";
    platforms = [ "x86_64-linux" ];
  };
})
