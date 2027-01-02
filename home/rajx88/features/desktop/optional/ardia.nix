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
  # It leaves the default browser alone and registers as an HTML/HTTP(S)
  # handler; pick it per-link via the desktop entry or set xdg.mimeApps if you
  # want it as default.
  home.packages = [ inputs.ardia.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  home.persistence."/persist".directories = [
    ".local/share/ardia-gpui" # profiles, tabs, history, cookies, settings
    ".config/ardia" # config, themes, plugins, CLI skill
  ];
}
