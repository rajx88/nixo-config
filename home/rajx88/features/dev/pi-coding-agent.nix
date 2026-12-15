{
  pkgs,
  lib,
  config,
  ...
}:
let
  # The radar MCP server is only reachable where features/dev/radar.nix runs the
  # daemon (yuji, which has cluster access). Gate on that package so a host
  # without it (akarnae) doesn't point pi at a dead endpoint.
  hasRadar = lib.any (p: (p.pname or "") == "radar") config.home.packages;
in
{
  home.packages = [ pkgs.pi-coding-agent ];

  # User MCP config (discovered at ~/.pi/agent/mcp.json).
  #
  # CodeGraph is not an MCP server here: pi gets it from the
  # `@vndv/pi-codegraph` extension installed by features/dev/codegraph.nix.
  # The CodeGraph MCP server only exposes `codegraph_explore`, so an MCP entry
  # would be a strict subset of the extension's 8 tools.
  home.file.".pi/agent/mcp.json".text = builtins.toJSON {
    "$schema" = "https://pi.dev/schemas/mcp.schema.json";
    mcpServers = lib.optionalAttrs hasRadar {
      radar = {
        type = "http";
        url = "http://localhost:9280/mcp";
        description = "Radar Kubernetes cluster inspection and diagnostics";
      };
    };
  };

  home.persistence."/persist".directories = [
    ".pi"
  ];
}
