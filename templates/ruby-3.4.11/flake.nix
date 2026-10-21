{
  description = "Ruby 3.4.11 (pinned) dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # Pinned to the exact nixpkgs commit that ships Ruby 3.4.11
    nixpkgs-ruby3411.url = "github:NixOS/nixpkgs/5adc50831c259f87faeb09ddf930d43597197473";
  };

  outputs = { nixpkgs, nixpkgs-ruby3411, ... }:
    let
      forAllSystems = fn: nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system:
        fn {
          pkgs = nixpkgs.legacyPackages.${system};
          rubyPkgs = nixpkgs-ruby3411.legacyPackages.${system};
        }
      );
    in
    {
      devShells = forAllSystems ({ pkgs, rubyPkgs }: {
        default = pkgs.mkShell {
          packages = [
            rubyPkgs.ruby_3_4
            pkgs.nodejs_24
            pkgs.corepack
            pkgs.postgresql_16
            pkgs.libffi
            pkgs.libyaml
            pkgs.zlib
            pkgs.pkg-config
            pkgs.openssl
            pkgs.heroku
          ];

          shellHook = ''
            export PGDATA="$PWD/.pgdata"
            export LANG=en_US.UTF-8
            export COREPACK_INSTALL_DIR="$PWD/.corepack"
            mkdir -p "$COREPACK_INSTALL_DIR"
            corepack enable --install-directory "$COREPACK_INSTALL_DIR" 2>/dev/null || true
            export PATH="$COREPACK_INSTALL_DIR:$PATH"

            if [ ! -d "$PGDATA" ]; then
              echo "Initializing PostgreSQL database..."
              initdb -D "$PGDATA" --no-locale --encoding=UTF8
            fi
            if ! pg_ctl -D "$PGDATA" status > /dev/null 2>&1; then
              pg_ctl -D "$PGDATA" -l "$PGDATA/postgresql.log" start
            fi
          '';
        };
      });
    };
}
