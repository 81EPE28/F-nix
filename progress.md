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

## Completed Milestones

- [x] Audited `.#devShells.x86_64-linux.default` closure (`1,689` total `.drv`s, `165` early `stage0`/`mes`/`tinycc` bootstrap `.drv`s).
- [x] Created `pkgs/minimal-bootstrap.nix` and wired `minimal-probe`, `musl-tcc-probe`, and `devShells.minimal` in `flake.nix`.
- [x] Built and ran `musl-tcc-probe` (`finix-musl-tcc-ok`, `726` `.drv`s, confirmed no dynamic section via `readelf -d`).
- [x] Pinned `lon.nix` + `lon.lock` in `~/Documents/F-pkgs` so `nix flake show /home/EPE/Documents/F-pkgs` evaluates purely.
- [x] Replaced `[[ ... ]]` bashisms in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.

## Active & Upcoming Tasks

- [ ] **Find and remove all software that sucks (`SUCKS.md` / `rocks-and-sucks.md`):** Audit `F-nix` (`modules/`, `overlays/`, `pkgs/`) and `F-pkgs` (`pkgs/`, `default.nix`) to locate and purge `gnumake`, `sh`, `glibc`, `gcc`/`clang`, `cmake`/`meson`/`autotools`/`ninja`, `GNU coreutils`/`util-linux`, `PAM`/`sudo`/`polkit`, `udev`/`mdevd` (`skalibs`), `ncurses`/`readline`/`libedit`/`glib`/`GMP`/`OpenSSL`, and `D-Bus`.
- [ ] **Add standalone packages to `F-pkgs` (`qbe`, `cproc`, `sbase`, `ubase`, `oksh`, `samurai`, `sdhcp`):** Keep each derivation small and self-contained in `~/Documents/F-pkgs/pkgs/`.
- [ ] **Wire `F-pkgs` into `F-nix` (`lon.nix` now, `nixtamal` later):** Consume `F-pkgs` packages in `F-nix` without adding bloat to `F-nix`.
- [ ] **Static suckless / `oasislinux` desktop layer:** Add minimal windowing/terminal/device tools once static base utilities are verified.
- [ ] **Replace `mdevd` with suckless `smdev` (+ `nldev`):** Package `smdev` and `nldev` in `F-pkgs`, add a `services.smdev` module in `F-nix`, and drop `mdevd` (`skalibs`) support once verified.
- [x] **Parameterize static vs. non-static builds via helper functions:** Added `static ? true` to `F-pkgs/pkgs/mk-tcc-pkg.nix` instead of hardcoding `-static`.

## Command Reality-Check Log

- `2026-11-30`: Fixed `tinycc-musl` + `minimal-bootstrap.musl` wiring, built and ran `musl-tcc-probe` (`finix-musl-tcc-ok`, `726` `.drv`s, no dynamic section), and updated `F-pkgs` + `progress.md`.
