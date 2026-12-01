{
  pkgs ? import (import ./lon.nix).nixpkgs { },
}:
builtins.derivation {
  name = "finix-shell";
  system = pkgs.stdenv.hostPlatform.system;
  builder = pkgs.runtimeShell;
  args = [
    "-c"
    ''
      mkdir -p "$out"
    ''
  ];
}
