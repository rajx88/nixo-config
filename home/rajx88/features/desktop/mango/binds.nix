{
  config,
  lib,
  pkgs,
  ...
}:
let
  terminal = config.home.sessionVariables.TERM;
  vaultPath = config.home.sessionVariables.VAULT_PATH;
  files = "${pkgs.luciole}/bin/luciole";

  grim = "${pkgs.grim}/bin/grim";
  slurp = "${pkgs.slurp}/bin/slurp";
  wl-copy = "${pkgs.wl-clipboard}/bin/wl-copy";
  screenshot = pkgs.writeShellScript "screenshot" ''
    geom=$(${slurp}) || exit 1
    file=${config.xdg.userDirs.extraConfig.SCRNSHTS}/$(date +%Y-%m-%d_%H-%M-%S).png
    ${grim} -g "$geom" "$file" && ${wl-copy} --type image/png < "$file"
  '';
  pactl = "${pkgs.pulseaudio}/bin/pactl";
  playerctl = "${config.services.playerctld.package}/bin/playerctl";
  handy = "${pkgs.handy}/bin/handy";
  lootingGlass = "${pkgs.looting-glass}/bin/lootingglass";

  notify = "${pkgs.libnotify}/bin/notify-send";

  # Launch whatever xdg says handles https, like the hyprland binds do. Using
  # $BROWSER here expanded mango's environment, which only picks up the
  # home-manager session variables at login: after switching the default
  # browser, the running compositor still opened the old one until re-login.
  gtk-launch = "${pkgs.gtk3}/bin/gtk-launch";
  xdg-mime = "${pkgs.xdg-utils}/bin/xdg-mime";
  defaultApp = type: "${gtk-launch} $(${xdg-mime} query default ${type})";
in
{
  wayland.windowManager.mango.settings = {
    bind = [
      # ── Terminal ──
      "SUPER+SHIFT,t,spawn,${terminal}"

      # ── App speed dial ──
      "SUPER+SHIFT,b,spawn_shell,${defaultApp "x-scheme-handler/https"}"
      "SUPER+SHIFT,e,spawn,${files}"
      "SUPER+SHIFT,slash,spawn,1password"

      # ── Looting Glass (Path of Exile 2 price check) ──
      "SUPER+SHIFT,g,spawn,${lootingGlass} trigger price-check"

      # ── Core WM ──
      "SUPER+SHIFT,q,killclient"
      "SUPER,f,togglemaximizescreen"
      "SUPER+SHIFT,f,togglefullscreen"
      "SUPER+SHIFT,space,togglefloating"
      "SUPER,s,zoom"
      "SUPER,Tab,toggleoverview"
      "SUPER,r,reload_config"

      # ── Layouts (dedicated keys) ──
      "SUPER,n,setlayout,scroller"
      "SUPER,m,setlayout,tile"
      "SUPER,comma,setlayout,right_tile"
      "SUPER,period,setlayout,tgmix"

      # ── Monitor profile switcher ──
      "SUPER+SHIFT,d,spawn,mprofile-menu"

    ]
    ++ [

      # ── Focus direction ──
      "SUPER,Left,focusdir,left"
      "SUPER,Right,focusdir,right"
      "SUPER,Up,focusdir,up"
      "SUPER,Down,focusdir,down"
      "SUPER,h,focusdir,left"
      "SUPER,l,focusdir,right"
      "SUPER,k,focusdir,up"
      "SUPER,j,focusdir,down"

      # ── Swap windows ──
      "SUPER+SHIFT,Left,exchange_client,left"
      "SUPER+SHIFT,Right,exchange_client,right"
      "SUPER+SHIFT,Up,exchange_client,up"
      "SUPER+SHIFT,Down,exchange_client,down"
      "SUPER+SHIFT,h,exchange_client,left"
      "SUPER+SHIFT,l,exchange_client,right"
      "SUPER+SHIFT,k,exchange_client,up"
      "SUPER+SHIFT,j,exchange_client,down"

      # ── Monitor focus ──
      "SUPER+ALT,Left,focusmon,left"
      "SUPER+ALT,Right,focusmon,right"
      "SUPER+ALT,h,focusmon,left"
      "SUPER+ALT,l,focusmon,right"

      # ── Move client to monitor ──
      "SUPER+ALT+SHIFT,Left,tagmon,left"
      "SUPER+ALT+SHIFT,Right,tagmon,right"
      "SUPER+ALT+SHIFT,h,tagmon,left"
      "SUPER+ALT+SHIFT,l,tagmon,right"

      # ── Resize (scroller proportion presets) ──
      "SUPER,minus,switch_proportion_preset,prev"
      "SUPER,equal,switch_proportion_preset,next"

      # ── Scratchpads ──
      "SUPER,u,toggle_scratchpad"
      "SUPER+SHIFT,u,minimized"
      "SUPER+SHIFT,n,toggle_named_scratchpad,scratchpad.notes,none,ghostty --class=scratchpad.notes -e zsh -ic 'nvim ${vaultPath}'"
      "SUPER+SHIFT,m,toggle_named_scratchpad,scratchpad.todo,none,ghostty --class=scratchpad.todo -e zsh -ic 'nvim ${vaultPath}/scratchpad.md'"

      # ── Noctalia ──
      "SUPER,space,spawn,fuzzel"
      "SUPER+SHIFT,w,spawn,noctalia msg panel-toggle control-center"
      "SUPER,Escape,spawn,noctalia msg panel-toggle session"
      "SUPER,backspace,spawn,swaylock-lock"

      # ── Volume ──
      "NONE,XF86AudioRaiseVolume,spawn,${pactl} set-sink-volume @DEFAULT_SINK@ +5%"
      "NONE,XF86AudioLowerVolume,spawn,${pactl} set-sink-volume @DEFAULT_SINK@ -5%"
      "NONE,XF86AudioMute,spawn,${pactl} set-sink-mute @DEFAULT_SINK@ toggle"
      "SHIFT,XF86AudioMute,spawn,${pactl} set-source-mute @DEFAULT_SOURCE@ toggle"
      "NONE,XF86AudioMicMute,spawn,${pactl} set-source-mute @DEFAULT_SOURCE@ toggle"

      # ── Screenshot ──
      "SUPER+SHIFT,p,spawn_shell,${screenshot}"

      # ── Dictation (Handy): press to start, press to stop ──
      # Mango owns the dictation key: Handy's own global shortcut clashes with
      # a Mango bind, and its `--toggle-transcription` action is the raw
      # transcript. `--toggle-post-process` runs the same recording through
      # Handy's post-processing (OpenCode Go via the localhost shim), which is
      # what we want by default; keep raw on SUPER+ALT,d for verbatim text
      # (SUPER+SHIFT,d is `mprofile-menu`).
      "SUPER,d,spawn,${handy} --toggle-post-process"
      "SUPER+ALT,d,spawn,${handy} --toggle-transcription"
      "SUPER+CTRL,Escape,spawn,${handy} --cancel"
    ]
    ++ (lib.optionals config.services.playerctld.enable [
      "NONE,XF86AudioNext,spawn,${playerctl} next"
      "NONE,XF86AudioPrev,spawn,${playerctl} previous"
      "NONE,XF86AudioPlay,spawn,${playerctl} play-pause"
      "NONE,XF86AudioStop,spawn,${playerctl} stop"
    ]);

    mousebind = [
      "SUPER,btn_left,moveresize,curmove"
      "SUPER,btn_right,moveresize,curresize"
    ];
  };
}
