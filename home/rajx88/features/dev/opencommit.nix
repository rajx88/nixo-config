{ pkgs, ... }: {
  home.packages = with pkgs; [
    # Local 4.0.0: nixpkgs is on 3.3.12, and 4.0.0 is a high-severity
    # security release. Maintained by pkgs/update.sh.
    opencommit
  ];

  home.persistence."/persist".files = [
    ".opencommit"
    ".opencommitignore"
    ".opencommit_migrations"
    ".opencommit-models.json"
  ];
}
