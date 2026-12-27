{ pkgs, ... }: {
  imports = [
    ./lutris.nix
    ./steam.nix
    ./looting-glass.nix
  ];

  home = {
    persistence."/persist".directories = [
      "games"
    ];
  };
}
