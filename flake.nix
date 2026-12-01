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
        runner = nixpkgs.legacyPackages.${system}.writeShellApplication {
          name = "aoc-2026";
          runtimeInputs = [ packages.default ];
          text = ''
            if (( $# > 0 )); then
              exec bend "$@"
            fi

            exec bend src/main.bend
          '';
        };
      in {
        default = {
          type = "app";
          program = "${runner}/bin/aoc-2026";
        };
      }) bend.packages;

    devShells = nixpkgs.lib.mapAttrs (system: packages: {
      default = nixpkgs.legacyPackages.${system}.mkShellNoCC {
        packages = [ packages.default ];
      };
    }) bend.packages;
  };
}
