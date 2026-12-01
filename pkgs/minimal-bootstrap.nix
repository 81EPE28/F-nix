{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
}:
let
  sources = import ../lon.nix;
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import sources.f_pkgs { inherit pkgs system; };
  tinyccCompiler = resolvedFPkgs.tccCompiler;
  tinyccLibs = resolvedFPkgs.tccLibs;
  bootMusl = resolvedFPkgs.bootMusl;
  shBin =
    if builderBin != null then
      builderBin
    else
      "${resolvedFPkgs.dash}/bin/dash";
  mkProbe = name: outPath:
    builtins.derivation {
      inherit name system;
      builder = shBin;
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
  dash = resolvedFPkgs.dash;
  staticProbe = mkProbe "finix-minimal-probe" "$out/bin/probe";
  muslTccProbe = mkProbe "finix-musl-tcc-probe" "$out/bin/probe";
  minimalShell = import ../shell.nix {
    inherit pkgs system;
    fPkgs = resolvedFPkgs;
    builderBin = shBin;
  };
}
