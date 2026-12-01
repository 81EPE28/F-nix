# Finix Minimal Bootstrap Progress

Live reality-check log tracking verified derivation counts, causal chains, and completed steps.

## Verified Metrics (Baseline vs. Current)

| Target / Artifact | Closure Count (`.drv`) | Runtime Refs | Status |
| :--- | :--- | :--- | :--- |
| `.#devShells.x86_64-linux.default` (`nixfmt` + `statix`) | 1,689 | — | Initial baseline |
| `.#devShells.x86_64-linux.minimal` (`musl` + `sbase` + `oksh` + `samurai` + `tinycc-musl`) | 1,399 | — | Verified |
| `.#devShells.x86_64-linux.default` (`fPkgs.dash` + `fPkgs.sbase`) | 1,286 | — | Current (`stdenv-linux-no-cc.drv` via `fPkgs.dash`) |
| `samurai` / `cproc` / `qbe` / `ubase` / `sbase` (`F-pkgs` `mkTccPkg`) | 1,283 | 0 dynamic (`readelf -d`) | Verified static ELFs |
| `.#packages.x86_64-linux.musl-tcc-probe` (`stdenvNoCC` + `tinycc-musl` + `bootMusl`) | 726 | 1 (static ELF) | Verified (`finix-musl-tcc-ok`) |
| `dash-0.5.13.5-builtins-fetch` (`builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`) | 286 | 0 dynamic | Verified (`gcc-16.2.0`: 0, `glibc-2.44`: 0, `coreutils-static`: 0) |
| `tcc-musl-leaf-probe` (`builtins.derivation` + `tinycc-musl` + `bootMusl`) | 284 | 1 (static ELF) | Verified leaf floor |
| `pkgs.minimal-bootstrap.musl` | 283 | — | Verified (`musl` headers + libs, zero `xgcc`) |
| `pkgs.minimal-bootstrap.musl-tcc` | 244 | — | Verified (`musl` built by `tcc`, zero `gcc`/`glibc`) |
| `pkgs.minimal-bootstrap.tinycc-bootstrappable.compiler` | 153 | — | Pre-GCC bootstrap stage |

## Completed Milestones

- [x] Audited `.#devShells.x86_64-linux.default` closure (`1,689` -> `1,286` `.drv`s) and traced remaining bloat via `nix why-depends --derivation`.
- [x] Built and ran `musl-tcc-probe` (`726` `.drv`s, static ELF, no dynamic section).
- [x] Verified static `musl` builds in `F-pkgs` (`sbase`, `ubase`, `samurai`, `qbe`, `cproc`) with zero dynamic ELF sections.
- [x] Proved `286`-`.drv` `dash` build via `builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl` (`0` `gcc-16.2.0`, `0` `glibc-2.44`, `0` `python3`, `0` `curl`).
- [x] Replaced non-POSIX shell tests in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.
- [x] Gated setuid `mount`/`umount` wrappers in `modules/security/wrappers/default.nix` on `pkgs ? ubase` without `pkgs.util-linux` fallback.
- [x] Removed `nixfmt-tree`, `nixfmt`, `statix`, `glibc` `/etc/rpc`, and `info`/`policycoreutils` references across `F-nix`.
- [x] Made `81EPE28/F-nix` public on GitHub.

## Numbered Causal Chains (Current `finix-shell.drv` = `1,286` `.drv`s)

Verified via `nix why-depends --derivation`:

1. **`finix-shell.drv` -> `dash-0.5.13.5.drv` (`F-pkgs`) -> `stdenv-linux-no-cc.drv`**:
   `stdenv-linux-no-cc.drv` is the single remaining bridge pulling `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` into `finix-shell.drv`.
2. **`mk-tcc-pkg.nix` (`stdenvNoCC` + `pkgs.gnumake` + `pkgs.fetchurl`)**:
   `F-pkgs` packages (`dash`, `sbase`, `ubase`, `samurai`, `qbe`, `cproc`) still inherit `stdenvNoCC` / `pkgs.fetchurl` / `pkgs.gnumake`, propagating `python3` (`59`), `gcc-16.2.0` (`6`), `glibc-2.44` (`5`), `gnumake` (`7`), `perl-5` (`6`), and `bison-3` (`6`).

## Active & Upcoming Tasks

- [ ] **Port `F-pkgs/pkgs/mk-tcc-pkg.nix` & `F-pkgs/pkgs/dash.nix` off `stdenvNoCC` / `pkgs.gnumake` / `pkgs.fetchurl`:** Switch to `builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl` (`286`-`.drv` pattern) so `finix-shell.drv` drops `stdenv-linux-no-cc.drv`, `gcc-16.2.0`, `glibc-2.44`, and `coreutils-static-9.11`.
- [ ] **Re-verify `finix-shell.drv` closure after `F-pkgs` cutover:** Confirm `gcc-16.2.0`, `glibc-2.44`, `coreutils-static-9.11`, `python3`, `perl-5`, and `bison-3` all hit `0`.
- [ ] **Continue `SUCKS.md` purge across `F-nix` and `F-pkgs`:** Eliminate remaining `gnumake`, non-POSIX shells, `GNU coreutils`/`util-linux`, `PAM`/`sudo`/`polkit`, `mdevd` (`skalibs`), and `D-Bus` coupling.
- [ ] **Add standalone static packages to `F-pkgs` (`mrsh`, `sdhcp`, `smdev`, `nldev`, `sinit`):** Build via the `stdenvNoCC`-free `mk-tcc-pkg.nix` helper.
- [ ] **Replace `mdevd` with `smdev` + `nldev` in `F-nix`:** Wire `services.smdev` and drop `mdevd` (`skalibs`) once verified.

## Command Reality-Check Log

- `2026-11-30`: Traced `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` in `finix-shell.drv` (`1,286` `.drv`s) via `nix why-depends --derivation` directly to `dash-0.5.13.5.drv -> stdenv-linux-no-cc.drv`; pruned stale intermediate probe logs from `progress.md` and switched `81EPE28/F-nix` visibility to `public`.
