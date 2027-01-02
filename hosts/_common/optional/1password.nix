{
  pkgs,
  lib,
  ...
}:
{
  # Enable the unfree 1Password packages

  environment.etc = {
    "1password/custom_allowed_browsers" = {
      text = ''
        zen
        zen-beta
        # Ardia (Chromium/Helium shell): launcher `ardia` execs `ardia-launch`
        ardia
        ardia-launch
      '';
      mode = "0755";
    };
  };

  # this needs to be here to integrate with the browser plugin
  # todo make this conditional for different hosts???
  programs = {
    _1password.enable = true;
    _1password-gui = {
      enable = true;
      polkitPolicyOwners = [ "rajx88" ];
      # package = pkgs._1password-gui-beta;
    };
  };
}
