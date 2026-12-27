{ pkgs, ... }:
{
  # Wayland-native Path of Exile 1 & 2 price checker. On mango (no
  # GlobalShortcuts portal) shortcuts are bound in the window manager to
  # `lootingglass trigger <id>` (see features/desktop/mango/binds.nix).
  home.packages = [
    pkgs.looting-glass
  ];

  home.persistence."/persist".directories = [
    ".config/lootingglass"
  ];
}
