{
  mattware,
  version ? null,
}:
{ lib, self, ... }:
{
  perSystem =
    {
      system,
      pkgs,
      config,
      ...
    }:
    let
      fromGoMod = version == null;
      v = builtins.replaceStrings [ "." ] [ "_" ] version;

      package =
        if fromGoMod then
          mattware.packages.${system}.go-bin.fromGoMod config.nix-devshell.go.goMod
        else
          mattware.packages.${system}."go-bin_${v}";
    in
    {
      options.nix-devshell.go = {
        package = lib.mkOption {
          type = lib.types.package;
          default = package;
          defaultText = lib.literalExpression (
            if fromGoMod then
              "mattware.packages.\${system}.go-bin.fromGoMod ./go.mod"
            else
              "mattware.packages.\${system}.go-bin_${v}"
          );
        };
      }
      // lib.optionalAttrs fromGoMod {
        goMod = lib.mkOption {
          type = lib.types.path;
          default = self.outPath + "/go.mod";
          description = ''
            go.mod or go.work file that selects the toolchain. The `toolchain`
            directive wins; otherwise the `go` directive states a minimum and
            the newest tracked patch of that minor is used.
          '';
        };
      };

      config = {
        devShells.go = pkgs.mkShell {
          packages = [
            config.nix-devshell.go.package
            pkgs.gopls
            pkgs.golangci-lint
            pkgs.gotestsum
          ];
        };
      };
    };
}
