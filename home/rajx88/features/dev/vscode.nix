{
  pkgs,
  lib,
  config,
  ...
}:
let
  hasCodegraph = lib.any (p: (p.pname or "") == "codegraph") config.home.packages;
in
{
  # VS Code (GitHub Copilot Chat) reads user MCP servers from mcp.json.
  home.file.".config/Code/User/mcp.json".text = builtins.toJSON {
    servers = lib.optionalAttrs hasCodegraph {
      codegraph = {
        type = "stdio";
        command = "${pkgs.codegraph}/bin/codegraph";
        args = [
          "serve"
          "--mcp"
        ];
      };
    };
  };

  home.persistence."/persist".directories = [
    # ".config/VSCodium"
    # ".vscode-oss/extensions"
    ".vscode"
    ".config/Code"
  ];
  programs.vscode = {
    enable = true;
    # package = pkgs.vscodium;
    profiles.default = {
      userSettings = {
        "nix.formatterPath" = "nixfmt";
      };

      # userSettings = {
      #   # needed for hyprland will crash imeediately without it
      #   "window.titleBarStyle" = "custom";
      #   "workbench.colorTheme" = "Rosé Pine Moon";
      #   "editor.fontFamily" = "${config.fontProfiles.monospace.name}, Consolas, 'Courier New', monospace";
      #   "editor.fontSize" = 14;
      # };

      # Can search for a package:
      # https://search.nixos.org/packages?channel=23.11&from=0&size=50&sort=relevance&type=packages&query=vscode-extensions
      extensions =
        with pkgs.vscode-extensions;
        [
          github.copilot
          jnoortheen.nix-ide
          mkhl.direnv
          ms-vscode.makefile-tools
        ]
        ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "rose-pine";
            publisher = "mvllow";
            version = "2.15.0";
            sha256 = "4l4KzxrLU34dIHI7ycypyN0yi2jzRs8voAD5HE4fgII=";
          }
        ];
    };
  };
}
