{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
}:
let
  sources = import ./lon.nix;
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import sources.f_pkgs { inherit pkgs system; };
  shBin =
    if builderBin != null then
      builderBin
    else
      "${resolvedFPkgs.dash}/bin/dash";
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
