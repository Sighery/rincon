{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: let
    forAllSystems = function:
      nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
        system: function nixpkgs.legacyPackages.${system}
      );
  in {
    devShells = forAllSystems (pkgs: {
      default = pkgs.mkShell {
        packages = with pkgs; [
          hugo
          exiftool
        ];

        shellHook = ''
          git config core.hooksPath .hooks
        '';
      };

      ci = pkgs.mkShellNoCC {
        packages = with pkgs; [
          hugo
        ];
      };
    });
  };
}
