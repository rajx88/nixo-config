{ pkgs, ... }: {
  home.packages = [
    # AppImage build of the GUI (nixpkgs' `bruno` compiles the Electron app).
    # `bruno-cli` still comes from nixpkgs, which is why the AppImage package is
    # named `bruno-appimage` instead of shadowing `bruno`.
    pkgs.bruno-appimage
    pkgs.bruno-cli
  ];

  home.persistence."/persist".directories = [ ".config/bruno" ];
}
