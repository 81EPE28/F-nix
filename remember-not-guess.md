# Remember — Verified Artifacts & Reusable Components (Do Not Guess)

Single source of truth for what has already been built, pinned, and verified across `F-nix` and `F-pkgs`. Reuse these exact paths, revisions, hashes, and helpers instead of re-deriving or guessing.

## 1. Verified Static Toolchains & Helpers (`F-pkgs`)

USE URL's so it works on any machine no matter the location 

- **Pinned Nixpkgs**: `import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; }` (`lon.nix` + `lon.lock` committed in `F-pkgs`).
- **Compiler & Libc (Zero `gcc`/`xgcc`/`glibc`)**:
  - `tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;` (`tinycc-musl-unstable-2025-12-03-compiler`)
  - `tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;` (`tinycc-musl-unstable-2025-12-03-libs`)
  - `bootMusl = pkgs.minimal-bootstrap.musl;` (`musl-1.2.6`, 283 `.drv`s, no `xgcc-16.2.0`)
- **Reusable Static Builder Helper (`F-pkgs/pkgs/mk-tcc-pkg.nix`)**:
  - Takes `{ stdenvNoCC, gnumake, tinyccCompiler, tinyccLibs, bootMusl }` and returns `{ pname, version, src, extraMakeFlags ? [ ] } -> derivation`.
  - Wraps `tcc` in `$TMPDIR/bin/tcc-static` (`exec "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "$@"`) and passes `CC`, `LD`, `AR="${tinyccCompiler}/bin/tcc -ar"`, `RANLIB=true`, `LDFLAGS="-static ..."`.
  - **Rule**: Prefer `mkTccPkg` in `F-pkgs/pkgs/` for standalone C/Makefile tools; use `pkgs.pkgsStatic.<pkg>` only when an upstream recipe avoids heavy closures.
  - **Rule**: Never use `pkgs.pkgsMusl` to compile packages in `F-pkgs` (it triggers a 242-`.drv` cross-build of `python3`/`tzdata`/`tcl`). Use `mkTccPkg` for standalone C/Makefile tools not in `pkgsStatic`.
  - **Rule**: Always `git add` new `.nix` files in `F-pkgs` before `nix build`, and match imported function arguments in `default.nix`.

## 2. Verified Probes & Modules (`F-nix`)

- **Repo Boundary Rule (`F-nix` vs. `F-pkgs`)**: Keep `F-nix` free of hardcoded package/toolchain shell wrappers; put standalone packages and minimal shell helpers in `F-pkgs`.
- **Shell & Module Cleanup (`F-nix`)**: `nixfmt-tree` removed from `flake.nix` and `nixfmt`/`statix` removed from `shell.nix` (`4b6f28d`); `glibc` `/etc/rpc` removed in `modules/networking/default.nix` (`3f9199b`); `glibc`/`info` hint and `policycoreutils` note cleaned in `modules/environment/default.nix` and `modules/finit/tmpfiles.nix`.
- **`F-nix#musl-tcc-probe`** (`pkgs/minimal-bootstrap.nix`): Built & executed (`finix-musl-tcc-ok`, `726` `.drv`s, `readelf -d`: no dynamic section).
- **POSIX Shell Cleanup (`F-nix`)**: non-POSIX shell tests already removed from `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.
- **Existing Modules in `F-nix` / `Fnixos` (Do Not Recreate From Scratch)**:
  - `modules/programs/sdhcp/default.nix`
  - `modules/programs/sh/default.nix`
  - `modules/programs/openresolv/default.nix`
  - `modules/finit/` (`default.nix`, `initrd.nix`, `mount.nix`, `tty.nix`, `tmpfiles.nix`, `switch-to-configuration.sh`)
  - `overlays/decoupling-init.nix`
  - `pkgs/finix-setup/` (`default.nix`, `finix-setup.c`)
