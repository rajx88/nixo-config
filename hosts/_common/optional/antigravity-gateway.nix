{
  ...
}:
{
  # Antigravity gateway config for this host (non-secret).
  #
  # This is Tier 1 in agy's precedence chain and is read by both the CLI and
  # the ACP server T3 spawns. The ACP server ignores AGY_LLM_GATEWAY_WIRE_PROTOCOL
  # and only honours gateway.wireProtocol from here; without it, generation
  # falls back to the genai wire protocol and NewAPI returns 404.
  #
  # The API key deliberately lives outside this file: /etc is a store symlink
  # and would expose it. It comes from ~/.config/antigravity/gateway.env via
  # the shell and the t3code unit.
  environment.etc."antigravity/admin_settings.json".text = builtins.toJSON {
    gateway = {
      enabled = true;
      url = "https://newapi.rx88.ws";
      wireProtocol = "openai";
    };
  };
}
