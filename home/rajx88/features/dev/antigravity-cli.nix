{
  pkgs,
  ...
}:
let
  # `agy` with the NewAPI gateway preconfigured. The harness key is read at
  # runtime from the persisted file, so no secret ever lands in the Nix store.
  #
  #   agy                  → NewAPI gateway (OpenAI wire protocol)
  #   AGY_GATEWAY=0 agy    → plain Google sign-in session
  #   agy models           → list the gateway catalog
  #
  # Tier vars route agy's internal flash/pro/flashLite requests through the
  # same gateway; without them background/subagent calls would fall back to
  # built-in Google model IDs that NewAPI doesn't serve. All three point at
  # Gemini so nothing outside the allowlist is ever requested.
  agyWrapped = pkgs.writeShellScriptBin "agy" ''
    key_file="''${XDG_DATA_HOME:-$HOME/.local/share}/newapi/harness-key"

    if [[ ''${AGY_GATEWAY:-1} != 0 && -z ''${AGY_LLM_GATEWAY_URL:-} && -s "$key_file" ]]; then
      export AGY_LLM_GATEWAY_URL="https://newapi.rx88.ws"
      export AGY_LLM_GATEWAY_WIRE_PROTOCOL="openai"
      export AGY_LLM_GATEWAY_API_KEY="$(< "$key_file")"
      # Allowlist: only Gemini models show up in /model and `agy models`.
      export AGY_LLM_GATEWAY_MODELS="github_copilot/gemini-3.8-flash,github_copilot/gemini-4-neon"
      export AGY_LLM_GATEWAY_TIER_FLASH="github_copilot/gemini-3.8-flash"
      export AGY_LLM_GATEWAY_TIER_PRO="github_copilot/gemini-4-neon"
      export AGY_LLM_GATEWAY_TIER_FLASH_LITE="github_copilot/gemini-3.8-flash"
    fi

    exec ${pkgs.antigravity-cli}/bin/agy "$@"
  '';
in
{
  # Only the wrapper goes on PATH: shipping pkgs.antigravity-cli too would
  # collide on bin/agy. It still builds as a wrapper dependency.
  home.packages = [ agyWrapped ];

  # State survives impermanence:
  #   .gemini/antigravity-cli  settings.json, conversations/, agents, logs
  #   .gemini/config           global MCP servers, skills, rules, hooks
  #   .config/antigravity      plugin-secrets.json fallback when no keyring
  #   .antigravity             gateway/user settings.json (lowest precedence)
  home.persistence."/persist".directories = [
    ".gemini/antigravity-cli"
    ".gemini/config"
    ".config/antigravity"
    ".antigravity"
  ];
}
