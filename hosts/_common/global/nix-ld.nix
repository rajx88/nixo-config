{ pkgs, ... }: {
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # JetBrains Toolbox / IDEs (non-Nix JBR needs these)
      wayland
      libxkbcommon
      libx11
      libxext
      libxrender
      libxtst
      libxi
      libxrandr
      libxcursor
      libxfixes
      libxinerama
      libxcomposite
      libxdamage
      fontconfig
      freetype
      zlib
      libGL
      libdrm
      mesa
      stdenv.cc.cc.lib # libstdc++
      ncurses # Gradle native-platform terminal detection
      # JCEF (embedded Chromium for task descriptions, etc.)
      glib
      nss
      nspr
      dbus
      atk
      at-spi2-atk
      cups
      expat
      libxcb
      pango
      cairo
      udev
      alsa-lib
      at-spi2-core
      libgbm
    ];
  };

  # Provide /bin/bash for scripts with #!/bin/bash shebangs (e.g. JetBrains Toolbox launchers).
  # /bin is symlinked to usr/bin during activation, so the binary must live in
  # /usr/bin; creating a real /bin directory breaks the binsh usr-merge step.
  system.activationScripts.binbash = ''
    mkdir -p /usr/bin
    ln -sfn ${pkgs.bash}/bin/bash /usr/bin/bash
  '';
}
