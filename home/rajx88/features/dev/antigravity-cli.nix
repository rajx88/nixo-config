{
  pkgs,
  ...
}:
{
  # Antigravity CLI (`agy`) — Google's Go TUI agent client for Antigravity.
  # Repo-local prebuilt package (pkgs/antigravity-cli) fed by Google's GCS
  # `latest`/manifest.json, so it tracks upstream without waiting on nixpkgs.
  # Unlike the IDE it has no Electron/GTK deps and works headless (bar the TUI).
  home.packages = [ pkgs.antigravity-cli ];

  # State survives impermanence:
  #   .gemini/antigravity-cli  settings.json, conversations/, agents, logs
  #   .gemini/config           global MCP servers, skills, rules, hooks
  #   .config/antigravity      plugin-secrets.json fallback when no keyring
  home.persistence."/persist".directories = [
    ".gemini/antigravity-cli"
    ".gemini/config"
    ".config/antigravity"
  ];
}
