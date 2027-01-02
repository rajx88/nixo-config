# Syncthing — carries Ardia's folder-based sync between akarnae and yuji.
#
# Ardia has no sync server and no account: it writes end-to-end encrypted
# files into a folder you choose. Use ~/Sync/ArdiaSync (persisted under
# /persist/home/rajx88/Sync) and let Syncthing keep that folder identical on
# both hosts. Turn sync on in Ardia with Settings › General › Sync and point it
# at that folder on each machine; the 24-word recovery phrase is the key.
#
# Only the work profile is meant to sync (Settings › Profiles › Sync this
# profile). Keep "All open tabs, not just pinned ones" off so the other host's
# tabs sit in the tab menu ("Your akarnae Tabs") until you pick one.
#
# Runs as the regular user, not the dedicated `syncthing` system user, so it
# can read ~/Sync without ACL gymnastics. The device identity (cert.pem and
# key.pem) and database live in the persisted home dirs (see
# home/rajx88/global/default.nix); without them every boot would mint a new
# device ID and orphan this host in the other machine's config.
#
# Pairing is a one-time manual step in the GUI on http://127.0.0.1:8384
# (device IDs are random per host, so the pairing cannot live in this file):
#   1. On akarnae, Actions › Show ID; on yuji, Add Remote Device with it.
#   2. On akarnae, Add Remote Device with yuji's ID and accept the share.
#   3. Add folder "ArdiaSync" at ~/Sync/ArdiaSync, shared with the other host.
# The resulting config.xml stays in ~/.config/syncthing (persisted).
{ ... }:
{
  services.syncthing = {
    enable = true;
    user = "rajx88";
    group = "users";

    dataDir = "/home/rajx88/.local/share/syncthing";
    configDir = "/home/rajx88/.config/syncthing";

    # TCP/UDP 22000 (transfers) and UDP 21027 (LAN discovery).
    openDefaultPorts = true;
  };
}
