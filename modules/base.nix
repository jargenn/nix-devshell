{ ... }:

{
  perSystem = { pkgs, ... }: {
    devShells.base = pkgs.mkShell {
      packages = with pkgs; [
        git
        just
        jujutsu
        curl
        wget
      ];
    };
  };
}
