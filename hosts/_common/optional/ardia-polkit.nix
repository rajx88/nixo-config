# Polkit action for Ardia's reauthentication prompt.
#
# Upstream's Nix package doesn't install the action file, so without this the
# `dev.ardia.linux.reauthenticate` check in Settings › Sync (Recovery Kit,
# Show Words) and password reveal is silently denied. The package ships the
# policy; adding it to the system path puts it in
# /run/current-system/sw/share/polkit-1/actions, which NixOS's patched polkitd
# scans. reloadTriggers makes the switch reload polkitd so the action is
# picked up without a reboot.
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.ardia-polkit ];

  systemd.services.polkit.reloadTriggers = [ pkgs.ardia-polkit ];
}
