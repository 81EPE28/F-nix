{
  pkgs ? import (import ./lon.nix).nixpkgs { },
  fPkgs ? null,
  system ? builtins.currentSystem,
}:
let
  shBin =
    if fPkgs != null && fPkgs ? dash then
      "${fPkgs.dash}/bin/dash"
    else
      pkgs.runtimeShell;
  sbaseBin =
    if fPkgs != null && fPkgs ? sbase then
      "${fPkgs.sbase}/bin"
    else
      "";
in
builtins.derivation {
  name = "finix-shell";
  inherit system;
  builder = shBin;
  args = [
    "-c"
    ''
      ${if sbaseBin != "" then "PATH=\"${sbaseBin}:\$PATH\"" else ""}
      mkdir -p "$out"
    ''
  ];
}
