{ pkgs, ... }: {
  home.packages = with pkgs; [
    zapzap
  ];

  # ZapZap keeps its settings in ~/.config/ZapZap and the account/link
  # database plus QtWebEngine session in ~/.local/share/ZapZap. Persist both
  # so the WhatsApp login survives reboots on impermanence hosts; the
  # ~/.cache/ZapZap WebEngine cache is disposable.
  home.persistence."/persist".directories = [
    ".config/ZapZap"
    ".local/share/ZapZap"
  ];
}
