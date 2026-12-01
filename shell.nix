{
  pkgs ? null,
  fPkgs ? null,
  system ? builtins.currentSystem,
  builderBin ? "/bin/sh",
}:
let
  shBin =
    if fPkgs != null && fPkgs ? dash then
      "${fPkgs.dash}/bin/dash"
    else
      "${builderBin}";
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
