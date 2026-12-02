{
  description = "Advent of Code 2026 in Lean 4";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      eachSystem = lib.genAttrs [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
    in {
      packages = eachSystem (system:
        let pkgs = pkgsFor system; in {
          default = pkgs.stdenv.mkDerivation {
            name = "aoc2026";
            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.unions [
                ./Aoc ./Main.lean ./Tests ./Proofs ./lakefile.toml ./lake-manifest.json
                ./lean-toolchain
              ];
            };
            nativeBuildInputs = [ pkgs.lean4 pkgs.makeWrapper ];
            dontConfigure = true;
            buildPhase = ''
              runHook preBuild
              lake build
              runHook postBuild
            '';
            doCheck = true;
            checkPhase = ''
              runHook preCheck
              lake test
              runHook postCheck
            '';
            installPhase = ''
              runHook preInstall
              install -Dm755 .lake/build/bin/aoc2026 "$out/bin/aoc2026"
              wrapProgram "$out/bin/aoc2026" --prefix PATH : ${lib.makeBinPath [ pkgs.curl ]}
              runHook postInstall
            '';
            meta.mainProgram = "aoc2026";
          };
        });

      checks = eachSystem (system: { inherit (self.packages.${system}) default; });

      devShells = eachSystem (system:
        let pkgs = pkgsFor system; in {
          default = pkgs.mkShell {
            packages = [ pkgs.lean4 pkgs.curl ];
          };
        });
    };
}
