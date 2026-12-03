{
  lib,
  pkgs,
  ...
}:
let
  # T3's built-in Antigravity driver always calls ACP `authenticate`, which
  # agy rejects when an admin gateway is enabled (it permits only "gateway").
  # This shim acknowledges `authenticate` and proxies everything else to the
  # real ACP server, so T3 keeps its native Antigravity feature set.
  agyAcpShim = pkgs.writeShellScript "agy" ''
    AGY_REAL=${pkgs.antigravity-cli}/bin/agy \
      exec ${pkgs.python3}/bin/python3 ${./agy-acp-shim.py} "$@"
  '';

  # Materialise the gateway key at activation instead of baking it into the
  # Nix store. Prefer a dedicated `agy-key` (a NewAPI token scoped to the two
  # Gemini models); fall back to the shared harness key.
  #
  # Only the secret and the CLI-only model allowlist live here. The gateway
  # URL and wire protocol are in /etc/antigravity/admin_settings.json, because
  # the ACP server T3 spawns ignores AGY_LLM_GATEWAY_WIRE_PROTOCOL and only
  # honours gateway.wireProtocol from the admin file.
  gatewayEnv = pkgs.writeShellScript "antigravity-gateway-env" ''
    set -eu

    key=""
    for candidate in \
      "$HOME/.local/share/newapi/agy-key" \
      "$HOME/.local/share/newapi/harness-key"
    do
      if [ -s "$candidate" ]; then
        key="$candidate"
        break
      fi
    done
    [ -n "$key" ] || exit 0

    umask 077
    mkdir -p "$HOME/.config/antigravity"
    tmp="$HOME/.config/antigravity/.gateway.env.tmp"
    {
      printf 'AGY_LLM_GATEWAY_API_KEY=%s\n' "$(cat "$key")"
      # The CLI honours this allowlist; ACP model discovery ignores it, so
      # T3 shows every model the token can reach. Scope `agy-key` in NewAPI
      # to the Gemini models to make T3 show only those.
      printf 'AGY_LLM_GATEWAY_MODELS=%s\n' "github_copilot/gemini-3.8-flash,github_copilot/gemini-4-neon"
      printf 'AGY_LLM_GATEWAY_TIER_FLASH=%s\n' "github_copilot/gemini-3.8-flash"
      printf 'AGY_LLM_GATEWAY_TIER_PRO=%s\n' "github_copilot/gemini-4-neon"
      printf 'AGY_LLM_GATEWAY_TIER_FLASH_LITE=%s\n' "github_copilot/gemini-3.8-flash"
    } > "$tmp"
    mv "$tmp" "$HOME/.config/antigravity/gateway.env"
    chmod 600 "$HOME/.config/antigravity/gateway.env"
  '';
in
{
  # The raw package: no PATH wrapper. The gateway comes from the admin file
  # plus the environment written below.
  home.packages = [ pkgs.antigravity-cli ];

  # T3 validates a custom Antigravity executable by its basename
  # (`agy`/`antigravity`), so expose the shim under a dedicated directory
  # instead of the profile, where it would shadow the real CLI.
  home.file.".local/share/antigravity/bin/agy".source = agyAcpShim;

  home.activation.antigravityGatewayEnv = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${gatewayEnv}
  '';

  # Terminal `agy` gets the key from the same file the t3code unit loads.
  programs.zsh.initContent = lib.mkAfter ''
    if [[ -f "$HOME/.config/antigravity/gateway.env" ]]; then
      set -a
      source "$HOME/.config/antigravity/gateway.env"
      set +a
    fi
  '';

  # State survives impermanence:
  #   .gemini/antigravity-cli  settings.json, conversations/, agents, logs
  #   .gemini/config           global MCP servers, skills, rules, hooks
  #   .config/antigravity      gateway.env (mode 600) + plugin secrets
  #   .antigravity             gateway/user settings.json (lowest precedence)
  home.persistence."/persist".directories = [
    ".gemini/antigravity-cli"
    ".gemini/config"
    ".config/antigravity"
    ".antigravity"
  ];
}
