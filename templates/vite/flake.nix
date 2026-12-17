{
  description = "React + Vite project";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.follows = "lautaro/flake-parts";

    lautaro = {
      url = "github:jargenn/nix-devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ flake-parts, lautaro, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      imports = with lautaro.flakeModules; [
        base
        react
      ];

      perSystem = { pkgs, config, ... }: {

        devShells.default = pkgs.mkShell {
          inputsFrom = with config.devShells; [
            base
            react
          ];
        };
      };
    };
}
