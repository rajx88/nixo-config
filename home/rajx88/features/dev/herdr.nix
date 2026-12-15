{
  pkgs,
  ...
}:
{
  # Herdr desktop UI (`herdr-app`) + the terminal backend (`herdr-core`/`hc`).
  # Both come from nixpkgs, which tracks upstream releases within a day or two
  # and serves them from the binary cache (no Rust/Zig build here).
  home.packages = [
    pkgs.herdr-desktop
    pkgs.herdr-core
  ];

  # herdr-app settings/mods, herdr-core config/templates, and the kept
  # terminal state. Without these a reboot loses every running terminal.
  home.persistence."/persist".directories = [
    ".config/herdr-app"
    ".config/herdr-core"
    ".local/share/herdr-core"
  ];
}
