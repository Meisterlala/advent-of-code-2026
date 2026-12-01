{
  description = "Advent of Code 2026";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    bend = {
      url = "github:bendlang/bend";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, bend, ... }: {
    apps = nixpkgs.lib.mapAttrs (system: packages:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        runner = pkgs.runCommand "aoc-2026" {
          nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
        } ''
          mkdir -p "$out/bin"
          makeWrapper ${packages.default}/bin/bend "$out/bin/aoc-2026" \
            --add-flags src/main.bend \
            --prefix PATH : ${nixpkgs.lib.makeBinPath [ packages.default pkgs.curl ]}
        '';
      in {
        default = {
          type = "app";
          program = "${runner}/bin/aoc-2026";
        };
      }) bend.packages;

    devShells = nixpkgs.lib.mapAttrs (system: packages:
      let pkgs = nixpkgs.legacyPackages.${system}; in {
        default = pkgs.mkShellNoCC {
          packages = [ packages.default pkgs.curl pkgs.elan pkgs.python3 ];
          # Bend 2.0.40's verifier requires this exact Lean release.
          env.ELAN_TOOLCHAIN = "leanprover/lean4:v4.34.0";
        };
      }) bend.packages;
  };
}
