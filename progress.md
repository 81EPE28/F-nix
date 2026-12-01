# Finix Minimal Bootstrap Progress

Live reality-check log tracking verified derivation counts, built artifacts, and completed steps after each command.

## Verified Metrics (Baseline vs. Current)

| Target / Artifact | Closure Count (`.drv`) | Runtime Refs | Status |
| :--- | :--- | :--- | :--- |
| `.#devShells.x86_64-linux.default` (`nixfmt` + `statix`) | 1,689 (165 early bootstrap) | — | Baseline |
| `.#packages.x86_64-linux.minimal-probe` (`stdenvNoCC` + `tinycc-musl`) | 837 (5 direct `.drv` inputs) | 1 (static ELF) | Verified (`finix-minimal-ok`) |
| `.#devShells.x86_64-linux.minimal` (`musl` + `sbase` + `oksh` + `samurai` + `tinycc-musl`) | 1,399 | — | Verified (`oksh-7.9.drv`, `samurai-1.3.drv` present) |
| `builtins.derivation` raw `tinycc-musl` probe | 505 | 1 (static ELF) | Traced to `xgcc-16.2.0` via `musl-1.2.6` |
| `pkgs.minimal-bootstrap.tinycc-bootstrappable.compiler` | 153 | — | Pre-GCC bootstrap stage |
| `pkgs.minimal-bootstrap.musl-tcc` | 244 | — | Verified (`musl` libc built by `tcc`, zero `gcc`/`xgcc`/`glibc`) |
| `pkgs.minimal-bootstrap.musl` | 283 | — | Verified (`musl` headers+libs, no `xgcc-16.2.0`) |
| `.#packages.x86_64-linux.musl-tcc-probe` (`stdenvNoCC` + `tinycc-musl` + `minimal-bootstrap.musl`) | 726 | 1 (static ELF) | Built & verified (`finix-musl-tcc-ok`, no dynamic section) |
| `samurai` (`samu`) via `F-pkgs` (`mkTccPkg`) | 1,283 total `.drv`s (`stdenvNoCC` + `musl` + `tinycc-musl`) | 0 dynamic (`readelf -d`) | Verified (`150.8 KiB`, static ELF) |
| `cproc` (`cproc`, `cproc-qbe`) via `F-pkgs` (`mkTccPkg`) | Static `tcc` + `musl` (`mkTccPkg`) | 0 dynamic (`readelf -d`) | Verified (`274.7 KiB`, static ELF) |
| `qbe` (`qbe`) via `F-pkgs` (`mkTccPkg`) | Static `tcc` + `musl` (`mkTccPkg`) | 0 dynamic (`readelf -d`) | Verified (`417.6 KiB`, static ELF) |
| `ubase` (`mount`, etc.) via `F-pkgs` (`mkTccPkg`) | Static `tcc` + `musl` (`mkTccPkg`) | 0 dynamic (`readelf -d`) | Verified (`2.7 MiB`, static ELF) |
| `sbase` (`ls`, etc.) via `F-pkgs` (`mkTccPkg`) | 1,283 total `.drv`s (`stdenvNoCC` + `musl` + `tinycc-musl`) | 0 dynamic (`readelf -d`) | Verified (`5.2 MiB`, static ELF) |

## Completed Milestones

- [x] Audited `.#devShells.x86_64-linux.default` closure (`1,689` total `.drv`s, `165` early `stage0`/`mes`/`tinycc` bootstrap `.drv`s).
- [x] Created `pkgs/minimal-bootstrap.nix` and wired `minimal-probe`, `musl-tcc-probe`, and `devShells.minimal` in `flake.nix`.
- [x] Built and ran `musl-tcc-probe` (`finix-musl-tcc-ok`, `726` `.drv`s, confirmed no dynamic section via `readelf -d`).
- [x] Pinned `lon.nix` + `lon.lock` in `~/Documents/F-pkgs` so `nix flake show https://github.com/81EPE28/F-pkgs` evaluates purely.
- [x] Replaced non-POSIX shell tests in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.
- [x] Dropped autotools-based `dash` from `F-pkgs/default.nix` (`d5e90f9`) and verified static builds of `sbase`, `ubase`, `samurai`, `qbe`, and `cproc` with no dynamic ELF section.
- [x] Gated setuid `mount`/`umount` wrappers in `modules/security/wrappers/default.nix` (`5dad5c0`) on `pkgs ? ubase` without `pkgs.util-linux` fallback.
- [x] Wired `F-pkgs` (`LON_OVERRIDE_f_pkgs` + `https://github.com/81EPE28/F-pkgs`), `overlays.finix-pkgs`, and `finix-*` package outputs into `flake.nix` and `pkgs/minimal-bootstrap.nix` (`5736759`).

## Active & Upcoming Tasks

- [ ] **Find and remove all software that sucks (`SUCKS.md` / `rocks-and-sucks.md`):** Audit `F-nix` (`modules/`, `overlays/`, `pkgs/`) and `F-pkgs` (`pkgs/`, `default.nix`) to locate and purge `gnumake`, non-POSIX shells, `glibc`, `gcc`/`clang`, `cmake`/`meson`/`autotools`/`ninja`, `GNU coreutils`/`util-linux`, `PAM`/`sudo`/`polkit`, `udev`/`mdevd` (`skalibs`), `ncurses`/`readline`/`libedit`/`glib`/`GMP`/`OpenSSL`, and `D-Bus`.
- [x] **Add core static packages to `F-pkgs` (`qbe`, `cproc`, `sbase`, `ubase`, `samurai`):** Built and verified with zero dynamic ELF sections in `~/Documents/F-pkgs/pkgs/`.
- [ ] **Add remaining standalone packages to `F-pkgs` (`mrsh`, `sdhcp`, `smdev`, `nldev`, `sinit`):** Keep each derivation small and self-contained in `~/Documents/F-pkgs/pkgs/`.
- [ ] **Wire `F-pkgs` into `F-nix` (`lon.nix` now, `nixtamal` later):** Consume `F-pkgs` packages in `F-nix` without adding bloat to `F-nix`.
- [ ] **Static suckless / `oasislinux` desktop layer:** Add minimal windowing/terminal/device tools once static base utilities are verified.
- [ ] **Package `sinit` and other minimal tools (`proc`, etc.) in `F-pkgs`:** Defer until core bloat/sucks cleanup is done; keep `finit` as the active init for now.
- [ ] **Replace `mdevd` with suckless `smdev` (+ `nldev`):** Package `smdev` and `nldev` in `F-pkgs`, add a `services.smdev` module in `F-nix`, and drop `mdevd` (`skalibs`) support once verified.
- [x] **Parameterize static vs. non-static builds via helper functions:** Added `static ? true` to `F-pkgs/pkgs/mk-tcc-pkg.nix` instead of hardcoding `-static`.

## Command Reality-Check Log

- `2026-11-30`: Fixed `tinycc-musl` + `minimal-bootstrap.musl` wiring, built and ran `musl-tcc-probe` (`finix-musl-tcc-ok`, `726` `.drv`s, no dynamic section), and updated `F-pkgs` + `progress.md`.
- `2026-11-30` (evening): Dropped `dash` in `F-pkgs` (`d5e90f9`), verified static ELFs for `sbase` (5.2 MiB), `ubase` (2.7 MiB), `samurai` (150.8 KiB), `qbe` (417.6 KiB), and `cproc` (274.7 KiB), removed `pkgs.util-linux` fallback in `modules/security/wrappers/default.nix` (`5dad5c0`), and wired `F-pkgs` + `overlays.finix-pkgs` into `flake.nix` (`5736759`).
- `2026-11-30` (late): Removed `nixfmt-tree` from `flake.nix` and `nixfmt`/`statix` from `shell.nix` (`4b6f28d`); dropped `glibc` `/etc/rpc` derivation in `modules/networking/default.nix` (`3f9199b`), `glibc`/`info` hint in `modules/environment/default.nix`, and `policycoreutils` comment in `modules/finit/tmpfiles.nix`; documented `rust` critique and CS/Wikipedia references in `SUCKS.md` and `rocks-and-sucks.md`.
