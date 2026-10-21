{
  description = "Plain Ruby 3.4 for live-coding sessions (no database, no Rails)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      forAllSystems = fn: nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system:
        fn nixpkgs.legacyPackages.${system}
      );
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.ruby_3_4 # ships with minitest, irb and bundler
            pkgs.entr     # rerun tests on save: ls *.rb | entr -c ruby test_*.rb
          ];
        };
      });
    };
}
