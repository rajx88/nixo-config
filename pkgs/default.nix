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
  omp = pkgs.callPackage ./omp { };
  cursor = pkgs.callPackage ./cursor { };
  radar = pkgs.callPackage ./radar { };
  radar-desktop = pkgs.callPackage ./radar-desktop { };
  twg = pkgs.callPackage ./twg { };
  t3code = pkgs.callPackage ./t3code { };
  t3code-cli = pkgs.callPackage ./t3code-cli { };
  bruno-appimage = pkgs.callPackage ./bruno-appimage { };
  pokebonk = pkgs.callPackage ./pokebonk { };
  moonfin = pkgs.callPackage ./moonfin { };
}
