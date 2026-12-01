{
  pkgs ? import (import ../lon.nix).nixpkgs { system = "x86_64-linux"; },
  fPkgs ? { },
}:
let
  muslPkgs = pkgs.pkgsMusl;
  tinyccCompiler = fPkgs.tccCompiler or pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tinyccLibs = fPkgs.tccLibs or pkgs.minimal-bootstrap.tinycc-musl.libs;
  sbasePkg = fPkgs.sbase or (pkgs.sbase or null);
  bootMusl = fPkgs.bootMusl or pkgs.minimal-bootstrap.musl;
in
{
  inherit
    muslPkgs
    tinyccCompiler
    tinyccLibs
    sbasePkg
    bootMusl
    ;

  minimalTools = [
    muslPkgs.musl
  ] ++ pkgs.lib.optional (sbasePkg != null) sbasePkg ++ [
    pkgs.oksh
    pkgs.samurai
    tinyccCompiler
    tinyccLibs
  ];

  staticProbe = pkgs.stdenvNoCC.mkDerivation {
    name = "finix-minimal-probe";
    dontUnpack = true;
    buildInputs = [
      tinyccCompiler
      tinyccLibs
      muslPkgs.musl
    ];
    buildPhase = ''
      mkdir -p $out/bin
      cat <<'CEOF' > probe.c
#include <unistd.h>
int main(void) {
  const char msg[] = "finix-minimal-ok\n";
  return write(1, msg, sizeof(msg) - 1) < 0 ? 1 : 0;
}
CEOF
      ${tinyccCompiler}/bin/tcc -static -B${tinyccLibs}/lib -I${muslPkgs.musl.dev}/include -L${muslPkgs.musl.out}/lib probe.c -o $out/bin/probe
    '';
    installPhase = "true";
  };

  muslTccProbe = pkgs.stdenvNoCC.mkDerivation {
    name = "finix-musl-tcc-probe";
    dontUnpack = true;
    buildPhase = ''
      cat <<'CEOF' > probe.c
#include <unistd.h>
int main(void) {
  const char msg[] = "finix-musl-tcc-ok\n";
  return write(1, msg, sizeof(msg) - 1) < 0 ? 1 : 0;
}
CEOF
      ${tinyccCompiler}/bin/tcc -static -B${tinyccLibs}/lib -I${bootMusl}/include -L${bootMusl}/lib probe.c -o $out
    '';
    installPhase = "true";
  };

  minimalShell = pkgs.mkShellNoCC {
    packages = [
      muslPkgs.musl
    ] ++ pkgs.lib.optional (sbasePkg != null) sbasePkg ++ [
      pkgs.oksh
      pkgs.samurai
      tinyccCompiler
    ];
  };
}
