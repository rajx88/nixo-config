{
  pkgs,
  lib,
  config,
  ...
}:
let
  hasCodegraph = lib.any (p: (p.pname or "") == "codegraph") config.home.packages;
  # The radar MCP server is only reachable where features/dev/radar.nix runs the
  # daemon (yuji, which has cluster access). Gate on that package so a host
  # without it (akarnae) doesn't point copilot at a dead endpoint.
  hasRadar = lib.any (p: (p.pname or "") == "radar") config.home.packages;

  mkZshCompletion = import ../../lib/zsh-completion.nix { inherit pkgs lib; };
in
{
  home.packages = [
    pkgs.copilot-cli
    # Generated at build time instead of spawning copilot on every shell init.
    (mkZshCompletion "copilot" pkgs.copilot-cli "copilot" "completion zsh")
  ];

  # User MCP config (discovered at ~/.copilot/mcp-config.json).
  home.file.".copilot/mcp-config.json".text = builtins.toJSON {
    mcpServers =
      lib.optionalAttrs hasCodegraph {
        codegraph = {
          type = "stdio";
          command = "codegraph";
          args = [
            "serve"
            "--mcp"
          ];
          tools = [ "*" ];
          # Keep codegraph_explore directly visible in the native tool list
          # (matches what `codegraph install -t copilot-cli` writes).
          deferTools = "never";
        };
      }
      // lib.optionalAttrs hasRadar {
        radar = {
          type = "http";
          url = "http://localhost:9280/mcp";
          tools = [ "*" ];
        };
      };
  };

  home.persistence."/persist".directories = [
    ".copilot" # auth, sessions, memories
  ];
}
