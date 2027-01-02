{
  inputs,
  pkgs,
  ...
}:
{
  # Ardia — the open-source Arc successor: Chromium (Helium) engine with a
  # native Rust/GPUI shell, sidebar, spaces, built-in uBlock Origin, and the
  # `ardia` CLI/MCP for agents. Packaged upstream (pkgs/ in the repo's
  # packaging/nix flake) from the official Linux tarball; browser and CLI ship
  # together as one derivation (`ardia` + `ardia-cli`).
  #
  # Enabled on akarnae and yuji; the shared global module makes it the default
  # browser (xdg.mimeApps + $BROWSER), so keep both hosts importing this file.
  # DRM streaming (Netflix/Disney+/Spotify) still needs brave-origin: Ardia's
  # Chromium has no Widevine CDM on Linux.
  #
  # Cross-machine sync (Settings › General › Sync) writes encrypted files to
  # ~/Sync/ArdiaSync; Syncthing carries that folder between the hosts (see
  # hosts/_common/optional/syncthing.nix).
  home.packages = [ inputs.ardia.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  home.persistence."/persist".directories = [
    ".local/share/ardia-gpui" # profiles, tabs, history, cookies, settings
    ".config/ardia" # config, themes, plugins, CLI skill
  ];
}
