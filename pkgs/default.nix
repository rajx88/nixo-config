# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
{ pkgs }: {
  # example = pkgs.callPackage ./example { };
  handy = pkgs.callPackage ./handy { };
  opencode = pkgs.callPackage ./opencode { };
  opencommit = pkgs.callPackage ./opencommit { };
  pi-coding-agent = pkgs.callPackage ./pi-coding-agent { };
  copilot-cli = pkgs.callPackage ./copilot-cli { };
  codegraph = pkgs.callPackage ./codegraph { };
  radar = pkgs.callPackage ./radar { };
  radar-desktop = pkgs.callPackage ./radar-desktop { };
  twg = pkgs.callPackage ./twg { };
  t3code = pkgs.callPackage ./t3code { };
  t3code-cli = pkgs.callPackage ./t3code-cli { };
  bruno-appimage = pkgs.callPackage ./bruno-appimage { };
  moonfin = pkgs.callPackage ./moonfin { };
  looting-glass = pkgs.callPackage ./looting-glass { };
  ardia-polkit = pkgs.callPackage ./ardia-polkit { };
}
