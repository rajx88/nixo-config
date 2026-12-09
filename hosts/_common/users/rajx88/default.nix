{
  pkgs,
  config,
  ...
}:
let
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  imports = [
    ../../optional/1password.nix
  ];

  users.mutableUsers = false;
  users.users.rajx88 = {
    isNormalUser = true;
    shell = pkgs.zsh;
    linger = true; # keep the user systemd instance alive across logout/boot so
    # calendar-scheduled user timers (e.g. codegraph-reindex) can actually fire
    # instead of only running while a session happens to be open.

    hashedPasswordFile = "/persist/passwords/user";

    extraGroups = [
      "wheel"
      "video"
      "audio"
    ]
    ++ ifTheyExist [
      "network"
      "networkmanager"
      "docker"
      "podman"
      "git"
      "libvirtd"
    ];

    packages = [ pkgs.home-manager ];
  };

  # homemanager module
  home-manager.users.rajx88 = import ../../../../home/rajx88/${config.networking.hostName}.nix;

  # Linger starts user@<uid> at boot, independent of logins, so HM's own
  # `Before=systemd-user-sessions.service` does not gate it. With impermanence
  # ~/.config/systemd/user is rebuilt by HM activation on every boot; if the
  # user manager loads units first, default.target misses every HM-enabled
  # unit (t3code, playerctld, radar, ...) and they stay dead until a manual
  # start. Order on the template since the uid is not pinned.
  systemd.services."user@".after = [ "home-manager-rajx88.service" ];

  security.pam.services = {
    swaylock = {
      enableGnomeKeyring = true;
    };
  };
}
