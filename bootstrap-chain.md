# Finix Bootstrap Causality Chain

Numbered causality chain from the raw `tinycc-musl` probe to the first heavy/GNU compiler in its derivation graph (store paths stripped).

## Generator Command

```sh
drv="$(nix eval --raw --impure --expr 'let pkgs = (import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; }); in (builtins.derivation { name = "finix-raw-probe"; system = "x86_64-linux"; builder = "${pkgs.minimal-bootstrap.tinycc-musl.compiler}/bin/tcc"; args = [ "-static" "-B${pkgs.minimal-bootstrap.tinycc-musl.libs}/lib" "-I${pkgs.pkgsMusl.musl.dev}/include" "-L${pkgs.pkgsMusl.musl.out}/lib" "-xc" "-" "-o" "${placeholder "out"}" ]; }).drvPath')" && sin_target="$(nix-store -qR "$drv" | grep -E '/[^/]+-(gcc-[0-9]|xgcc-|glibc-[0-9]|python3|rustc|bash-5)' | sort | head -n 1)" && nix why-depends --derivation "$drv" "$sin_target"
```

## Numbered Chain (Leaf to First Heavy Compiler)

1. finix-raw-probe
2. musl-1.2.6.drv[0m
3. bootstrap-stage2-stdenv-linux.drv[0m
4. bootstrap-stage2-gcc-wrapper-16.2.0.drv[0m
5. xgcc-16.2.0.drv[0m
