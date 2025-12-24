{
  description = "FASM2 - flat assembler g2";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils }:
    utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "fasm2";
          version = "2";

          src = pkgs.fetchurl {
            url = "https://flatassembler.net/fasm2.zip";
            sha256 = "sha256-QmAY/q6rTx2h+MX1y2Sp1KPHMhE7HNZ7wY1lAPvu4/4=";
          };

          nativeBuildInputs = [ pkgs.unzip  pkgs.makeWrapper ];

          unpackPhase = ''
              unzip $src
          '';

          installPhase = ''
            mkdir -p $out/bin
            mkdir -p $out/lib/fasm2/include

            install -Dm755 fasmg.x64 $out/bin/fasmg
            cp -r include/* $out/lib/fasm2/include
            cp license.txt $out/license.txt

            makeWrapper $out/bin/fasmg $out/bin/fasm2 \
                --set INCLUDE "$out/lib/fasm2/include" \
                --add-flags "-i \"include 'fasm2.inc'\""
          '';

          meta = with pkgs.lib; {
            description = "Flat Assembler 2";
            homepage = "https://flatassembler.net/";
            license = licenses.bsd3;
            platforms = platforms.linux;
          };
        };

        # Дозволяє запустити nix run .
        apps.default = utils.lib.mkApp { drv = self.packages.${system}.default; };
      });
}
