# Remember — Verified Artifacts & Reusable Components (Do Not Guess)

Single source of truth for what has already been built, pinned, and verified across `~/Documents/F-nix`, `~/Documents/F-pkgs`, and `~/Documents/Fnixos`. Reuse these exact paths, revisions, hashes, and helpers instead of re-deriving or guessing.

## 1. Verified Static Toolchains & Helpers (`~/Documents/F-pkgs`)

- **Pinned Nixpkgs**: `import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; }` (`lon.nix` + `lon.lock` committed in `F-pkgs`).
- **Compiler & Libc (Zero `gcc`/`xgcc`/`glibc`)**:
  - `tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;` (`tinycc-musl-unstable-2025-12-03-compiler`)
  - `tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;` (`tinycc-musl-unstable-2025-12-03-libs`)
  - `bootMusl = pkgs.minimal-bootstrap.musl;` (`musl-1.2.6`, 283 `.drv`s, no `xgcc-16.2.0`)
- **Reusable Static Builder Helper (`~/Documents/F-pkgs/pkgs/mk-tcc-pkg.nix`)**:
  - Takes `{ stdenvNoCC, gnumake, tinyccCompiler, tinyccLibs, bootMusl }` and returns `{ pname, version, src, extraMakeFlags ? [ ] } -> derivation`.
  - Wraps `tcc` in `$TMPDIR/bin/tcc-static` (`exec "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "$@"`) and passes `CC`, `LD`, `AR="${tinyccCompiler}/bin/tcc -ar"`, `RANLIB=true`, `LDFLAGS="-static ..."`.
  - **Rule**: Prefer existing `pkgs.pkgsStatic.<pkg>` recipes (like `pkgs.pkgsStatic.POSIX sh`) when available in `nixpkgs` instead of hand-rolling custom `./configure` wrappers.
  - **Rule**: Never use `pkgs.pkgsMusl` to compile packages in `F-pkgs` (it triggers a 242-`.drv` cross-build of `python3`/`tzdata`/`tcl`). Use `mkTccPkg` for standalone C/Makefile tools not in `pkgsStatic`.
  - **Rule**: Always `git add` new `.nix` files in `~/Documents/F-pkgs` before `nix build`, and match imported function arguments in `default.nix`.

## 2. Built & Verified Static Packages (`~/Documents/F-pkgs`)

| Attribute | Source / Recipe | Revision / Pin | Hash | Verification |
| :--- | :--- | :--- | :--- | :--- |
| `F-pkgs#POSIX sh` | `pkgs.pkgsStatic.POSIX sh` (`lon.nix`) | `pkgsStatic.POSIX sh` | via `lon.lock` | Built; `readelf -d ./result/bin/POSIX sh`: no dynamic section; ran `echo POSIX sh-static-ok` |
| `F-pkgs#sbase` | `git://git.suckless.org/sbase` | `055cc1ae1b3a13c3d8f25af0a4a3316590efcd48` | `sha256-brL6NL3xv0ZrAO9hWJRr1wQy6//UzwoF0Hxreqzar50=` | Built & ran `./result/bin/ls`; `readelf -d`: no dynamic section |
| `F-pkgs#ubase` | `git://git.suckless.org/ubase` | `e8249b40858651f60f9f7d6a5a68567c32a99c58` | `sha256-/XwDmhIBjISUyS1hBMcfBe5i4ISKj6sJTGb4lYfJqO0=` | Built; `readelf -d ./result/bin/dmesg`: no dynamic section |
| `F-pkgs#qbe` | `git://c9x.me/qbe.git` | `HEAD` | `sha256-o3yvzGoGZR81kJOMN76Gh8CS4L8mSQx2VzMWqgfVhS4=` | Source pinned & built via `mkTccPkg` |
| `F-pkgs#cproc` | `https://git.sr.ht/~mcf/cproc` | `d1c53ddf73d7c3f05e3a3e2c7a49506a2e0425a8` | `sha256-u9zlMI0NOLUXCXtEWw/c8gOgqeH6yAq+ZIqIoywPitU=` | Built & verified; `readelf -d ./result/bin/cproc`: no dynamic section |
| `F-pkgs#samurai` | `https://github.com/michaelforney/samurai.git` (`pkgs/samurai.nix` @ `eb87e7e2af5184df6679014a597bf922579a9b99`) | `b37524dbb762adfd140e5c306fc4b1aa258971bf` | `sha256-dBRshHereMM1s63zsWZPFATXCDXV5VG5eq4hoQayMLY=` | Built via `mkTccPkg`; `readelf -d ./result-1/bin/samu`: no dynamic section |

## 3. Verified Probes & Modules (`~/Documents/F-nix` & `~/Documents/Fnixos`)

- **Shell & Module Cleanup (`F-nix`)**: `nixfmt-tree` removed from `flake.nix` and `nixfmt`/`statix` removed from `shell.nix` (`4b6f28d`); `glibc` `/etc/rpc` removed in `modules/networking/default.nix` (`3f9199b`); `glibc`/`info` hint and `policycoreutils` note cleaned in `modules/environment/default.nix` and `modules/finit/tmpfiles.nix`.
- **`F-nix#musl-tcc-probe`** (`pkgs/minimal-bootstrap.nix`): Built & executed (`finix-musl-tcc-ok`, `726` `.drv`s, `readelf -d`: no dynamic section).
- **POSIX Shell Cleanup (`F-nix`)**: non-POSIX shell tests already removed from `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.
- **Existing Modules in `F-nix` / `Fnixos` (Do Not Recreate From Scratch)**:
  - `modules/programs/sbase/` (wired in `~/Documents/Fnixos/modules/programs/sbase/default.nix` to `fPkgs.sbase`)
  - `modules/programs/sdhcp/default.nix`
  - `modules/programs/sh/default.nix` & `modules/programs/ash/default.nix`
  - `modules/programs/openresolv/default.nix`
  - `modules/services/mdevd/default.nix`
  - `modules/finit/` (`default.nix`, `initrd.nix`, `mount.nix`, `tty.nix`, `tmpfiles.nix`, `switch-to-configuration.sh`)
  - `overlays/decoupling-init.nix`
  - `pkgs/finix-setup/` (`default.nix`, `finix-setup.c`)

## 4. Machine & Git Workflow Facts

- **Build Host (`omen`)**: `i7-7820HK` (8 threads), `15.56 GiB` RAM, NixOS 26.11 (`192.168.1.193`). Repos live at `~/Documents/F-nix`, `~/Documents/F-pkgs`, and `~/Documents/Fnixos`.
- **Client Host (`latitude5400`)**: Slower CPU; offload Nix builds to `omen`.
- **GitHub Auth**: If `git push`/`clone` hits a stale `/nix/store/...-gh-...` credential helper path, run `gh auth setup-git` instead of re-authenticating.
