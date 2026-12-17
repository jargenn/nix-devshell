{
  description = "devshell modules";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, treefmt-nix, ... }:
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
        };

        imports = [
          treefmt-nix.flakeModule
        ];

        templates = {
          rust = {
            path = ./templates/rust;
            description = "rust dev env template";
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
