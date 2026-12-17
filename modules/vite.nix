{ ... }:

{
  perSystem = { pkgs, ... }: {
    devShells.react = pkgs.mkShell {
      packages = with pkgs; [
        # For this to actually be useful I should pin a build to an exact version.
        nodejs_24
        pnpm
      ];

      shellHook = ''
        export PNPM_HOME="$PWD/.pnpm"
        export PATH="$PNPM_HOME:$PATH"
      '';
    };
  };
}
