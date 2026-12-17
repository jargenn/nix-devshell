{
  description = "devshell modules";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    mattware = {
      url = "github:mattrobenolt/nixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, treefmt-nix, ... }:
    let
      inherit (flake-parts.lib) importApply;
      withMattware = { inherit (inputs) mattware; };
      go = version: importApply ./modules/go.nix (withMattware // { inherit version; });
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      flake = {
        flakeModules = {
          base = ./modules/base.nix;
          rust = ./modules/rust.nix;
          vite = ./modules/vite.nix;
          go = {
            "1.24" = go "1.24";
            "1.25" = go "1.25";
            "1.26" = go "1.26";
            "1.27" = go "1.27";
            fromGoMod = importApply ./modules/go.nix (withMattware // { version = null; });
          };
        };

        imports = [
          treefmt-nix.flakeModule
          ./modules/base.nix
          # ./modules/nix.nix
          (go "1.27")
        ];

        templates = {
          rust = {
            path = ./templates/rust;
            description = "rust dev env template";
          };

          go = {
            path = ./templates/go;
            description = "Go dev env template";
          };

          vite = {
            path = ./templates/vite;
            description = "vite+ development environment";
          };
        };
      };

      perSystem = { ... }: {
        treefmt.config = {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
          programs.statix.enable = true;
          programs.deadnix.enable = true;
        };
      };
    };
}
