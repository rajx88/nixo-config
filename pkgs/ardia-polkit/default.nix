# Polkit action for Ardia, which upstream's Nix package omits.
#
# packaging/nix/package.nix copies only share/{applications,icons}, so
# share/polkit-1/actions/dev.ardia.linux.policy from the release tarball is
# dropped and `dev.ardia.linux.reauthenticate` is never registered with polkit.
# Ardia's Settings › Sync › Save Recovery Kit / Show Words (and revealing saved
# passwords) then get `Denied` from CheckAuthorization and fail silently on
# Linux (ardia-browser/ardia#15473, #15640).
#
# The policy file is copied verbatim from scripts/platform/linux in the same
# repo. Its update action is inert here: the Nix package replaces ardia-update
# with a stub and sets package-manager=nix.
{ runCommand }:
runCommand "ardia-polkit-policy" { } ''
  install -Dm644 ${./dev.ardia.linux.policy} \
    $out/share/polkit-1/actions/dev.ardia.linux.policy
''
