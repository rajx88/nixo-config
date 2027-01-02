{
  inputs,
  lib,
  pkgs,
  config,
  outputs,
  ...
}:
{
  imports = [
    ../features/cli
  ]
  ++ (builtins.attrValues outputs.homeManagerModules);

  nix = {
    package = lib.mkDefault pkgs.nix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      warn-dirty = false;
      download-buffer-size = 33554432;
    };
  };

  systemd.user.startServices = "sd-switch";

  programs = {
    home-manager.enable = true;
    git.enable = true;
  };

  xdg = {
    enable = true;
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/plain" = [ "code.desktop" ];
        "image/*" = [ "ardia.desktop" ];
        "text/html" = [ "ardia.desktop" ];
        "text/xml" = [ "ardia.desktop" ];
        "x-scheme-handler/http" = [ "ardia.desktop" ];
        "x-scheme-handler/https" = [ "ardia.desktop" ];
      };
    };
    userDirs = {
      enable = true;
      createDirectories = true;
      extraConfig = {
        GAMES = "${config.home.homeDirectory}/games";
        CODE = "${config.home.homeDirectory}/code";
        SCRNSHTS = "${config.home.homeDirectory}/Pictures/scrnshts";
      };
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-enable-primary-paste = true;
      };
    };
  };

  home = {
    username = lib.mkDefault "rajx88";
    homeDirectory = lib.mkDefault "/home/${config.home.username}";
    stateVersion = lib.mkDefault "26.05";
    sessionPath = [ "$HOME/.local/bin" ];
    sessionVariables = {
      FLAKE = "$HOME/code/nix/nixo-config";
      NH_FLAKE = "$HOME/code/nix/nixo-config";
      TERM = "ghostty";
      BROWSER = "ardia";
      VAULT_PATH = "${config.home.homeDirectory}/code/notes";
    };

    persistence."/persist".directories = [
      "Documents"
      "Downloads"
      "Pictures"
      "Videos"
      ".local/bin"
      "code"
      ".docker"
      # Syncthing (hosts/_common/optional/syncthing.nix): device identity +
      # database, and the shared folder Ardia's folder-sync writes into.
      ".config/syncthing"
      ".local/share/syncthing"
      "Sync"
    ];
  };
}
