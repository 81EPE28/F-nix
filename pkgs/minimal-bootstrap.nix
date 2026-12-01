{
  pkgs ? import (import ../lon.nix).nixpkgs { system = "x86_64-linux"; },
  fPkgs ? { },
  system ? builtins.currentSystem,
  builderBin ? "/bin/sh",
}:
let
  tinyccCompiler = fPkgs.tccCompiler or pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tinyccLibs = fPkgs.tccLibs or pkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = fPkgs.bootMusl or pkgs.minimal-bootstrap.musl;
  mkProbe = name: outPath:
    builtins.derivation {
      inherit name system;
      builder = builderBin;
      args = [
        "-c"
        ''
          set -e
          mkdir -p "$out/bin"
          printf '#include <unistd.h>\nint main(void){return write(1,"ok\n",3)<0?1:0;}\n' > "$TMPDIR/probe.c"
          "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "$TMPDIR/probe.c" -o "${outPath}"
        ''
      ];
    };
in
{
  inherit tinyccCompiler tinyccLibs bootMusl;
  staticProbe = mkProbe "finix-minimal-probe" "$out/bin/probe";
  muslTccProbe = mkProbe "finix-musl-tcc-probe" "$out/bin/probe";
  minimalShell = import ../shell.nix { inherit fPkgs system builderBin; };
}
