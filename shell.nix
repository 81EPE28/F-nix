{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
}:
let
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import (import ./nix/tamal { inherit system; }).f_pkgs { inherit pkgs system; };
  shBin =
    if builderBin != null then
      builderBin
    else
      "${resolvedFPkgs.mrsh}/bin/mrsh";
in
builtins.derivation {
  name = "finix-shell";
  inherit system;
  builder = shBin;
  args = [
    "-c"
    "mkdir -p \"$out\""
  ];
}
