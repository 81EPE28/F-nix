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
- [x] Pinned `lon.nix` + `lon.lock` in `F-pkgs` so `nix flake show https://github.com/F-pkgs` evaluates purely.
- [x] Replaced non-POSIX shell tests in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`.
- [x] Dropped autotools-based `dash` from `F-pkgs/default.nix` (`d5e90f9`) and verified static builds of `sbase`, `ubase`, `samurai`, `qbe`, and `cproc` with no dynamic ELF section.
- [x] Gated setuid `mount`/`umount` wrappers in `modules/security/wrappers/default.nix` (`5dad5c0`) on `pkgs ? ubase` without `pkgs.util-linux` fallback.
- [x] Wired `F-pkgs` (`LON_OVERRIDE_f_pkgs` + `https://github.com/F-pkgs`), `overlays.finix-pkgs`, and `finix-*` package outputs into `flake.nix` and `pkgs/minimal-bootstrap.nix` (`5736759`).

## Active & Upcoming Tasks

- [ ] **Find and remove all software that sucks (`SUCKS.md` / `rocks-and-sucks.md`):** Audit `F-nix` (`modules/`, `overlays/`, `pkgs/`) and `F-pkgs` (`pkgs/`, `default.nix`) to locate and purge `gnumake`, non-POSIX shells, `glibc`, `gcc`/`clang`, `cmake`/`meson`/`autotools`/`ninja`, `GNU coreutils`/`util-linux`, `PAM`/`sudo`/`polkit`, `udev`/`mdevd` (`skalibs`), `ncurses`/`readline`/`libedit`/`glib`/`GMP`/`OpenSSL`, and `D-Bus`.
- [x] **Add core static packages to `F-pkgs` (`qbe`, `cproc`, `sbase`, `ubase`, `samurai`):** Built and verified with zero dynamic ELF sections in `F-pkgs/pkgs/`.
- [ ] **Add remaining standalone packages to `F-pkgs` (`mrsh`, `sdhcp`, `smdev`, `nldev`, `sinit`):** Keep each derivation small and self-contained in `F-pkgs/pkgs/`.
- [ ] **Wire `F-pkgs` into `F-nix` (`lon.nix` now, `nixtamal` later):** Consume `F-pkgs` packages in `F-nix` without adding bloat to `F-nix`.
- [ ] **Static suckless / `oasislinux` desktop layer:** Add minimal windowing/terminal/device tools once static base utilities are verified.
- [ ] **Package `sinit` and other minimal tools (`proc`, etc.) in `F-pkgs`:** Defer until core bloat/sucks cleanup is done; keep `finit` as the active init for now.
- [ ] **Replace `mdevd` with suckless `smdev` (+ `nldev`):** Package `smdev` and `nldev` in `F-pkgs`, add a `services.smdev` module in `F-nix`, and drop `mdevd` (`skalibs`) support once verified.
- [x] **Parameterize static vs. non-static builds via helper functions:** Added `static ? true` to `F-pkgs/pkgs/mk-tcc-pkg.nix` instead of hardcoding `-static`.

## Command Reality-Check Log

- `2026-11-30`: Fixed `tinycc-musl` + `minimal-bootstrap.musl` wiring, built and ran `musl-tcc-probe` (`finix-musl-tcc-ok`, `726` `.drv`s, no dynamic section), and updated `F-pkgs` + `progress.md`.
- `2026-11-30` (evening): Dropped `dash` in `F-pkgs` (`d5e90f9`), verified static ELFs for `sbase` (5.2 MiB), `ubase` (2.7 MiB), `samurai` (150.8 KiB), `qbe` (417.6 KiB), and `cproc` (274.7 KiB), removed `pkgs.util-linux` fallback in `modules/security/wrappers/default.nix` (`5dad5c0`), and wired `F-pkgs` + `overlays.finix-pkgs` into `flake.nix` (`5736759`).
- `2026-11-30` (late): Removed `nixfmt-tree` from `flake.nix` and `nixfmt`/`statix` from `shell.nix` (`4b6f28d`); dropped `glibc` `/etc/rpc` derivation in `modules/networking/default.nix` (`3f9199b`), `glibc`/`info` hint in `modules/environment/default.nix`, and `policycoreutils` comment in `modules/finit/tmpfiles.nix`; documented `rust` critique and CS/Wikipedia references in `SUCKS.md` and `rocks-and-sucks.md`.

## Current Bootstrap Reality Check Progress (2026-11-30)

- **Phase 1 `builtins.derivation` shell test (`shell.nix` with `pkgs.runtimeShell`)**: Closure dropped from `726` to `548` `.drv`s, but `pkgs.runtimeShell` still pulls `33` `bash*` `.drv`s via `bash-5.3p20` -> `bootstrap-stage4-gcc-wrapper-16.2.0` -> `glibc-2.44-57` -> `gettext-1.0` -> `bash-5.3p20`.
- **Rules**: Opt-in only (zero default bloat); polyrepo separation (`F-nix` vs. `F-pkgs`); decoupling; never hardcode.
- **Starting focus (not a rule)**: Start with `x86_64-linux` and `dash` first, then expand over time.
- **Phase 2 `fPkgs.dash` builder swap (`shell.nix` + `flake.nix` + `lon.lock`)**: Replaced `pkgs.runtimeShell` builder with `fPkgs.dash` (`dash-0.5.13.5.drv`, static `musl` binary from `F-pkgs`) and wired `f_pkgs` in `lon.lock`. Direct references of `finix-shell.drv` are now strictly `dash-0.5.13.5.drv` and `sbase-0-unstable-2025-09-19.drv` (`1,286` transitive `.drv`s; remaining `bash*` derivations come from `mkTccPkg` / `stdenvNoCC` / `tinycc-musl` bootstrap).
- **Current `devShells.x86_64-linux.default` closure**: `726` `.drv`s (`shell.nix` uses `pkgs.mkShellNoCC { packages = [ ]; }`).
- **Bootstrap counts in closure**: `stage0` (`6`), `mes-0` (`3`), `tinycc` (`61`), `gcc-16.2.0` (`8`), `glibc-2.44` (`4`), `python3` (`1`), `perl-5` (`2`), `bison-3` (`4`), `gnumake` (`7`).

### Numbered Causal Chains (Tracing Back to the "Original Sin")

1. **[1] Original Sin — `pkgs.mkShellNoCC` (`nix-shell.drv`)**: `shell.nix` invokes `pkgs.mkShellNoCC` with empty `packages = [ ]`, anchoring the shell derivation to Nixpkgs `stdenv` shell infrastructure rather than a raw `builtins.derivation` or `F-pkgs` environment.
2. **[2] `stdenv-linux-no-cc` -> `glibc-2.44` & `python3-minimal`**: `stdenvNoCC` pulls `glibc-2.44-57.drv` (`4` `glibc-2.44` `.drv`s) and `python3-minimal-3.14.10.drv` (`1` `.drv`) through Nixpkgs hook/environment dependencies.
3. **[3] `stage0` (`6`) -> `mes-0` (`3`) -> `tinycc` (`61`) -> `gcc-16.2.0` (`8`)**: Full bootstrap provenance and compiler/libc derivations (`tinycc` `61`, `gcc-16.2.0` `8`, `stage0` `6`, `mes-0` `3`) sit in the derivation graph.
4. **[4] `gnumake` (`7`), `bison-3` (`4`), `perl-5` (`2`)**: Legacy build/parser/scripting derivations (`7`, `4`, `2` `.drv`s respectively) remain in the 726-`.drv` closure until replaced by `builtins.derivation` and `F-pkgs` (`samurai`, `byacc`, `cproc`, `qbe`, `sbase`, `ubase`).

### Follow-Up Rule for Every Next Step

- Re-run the `.#devShells.x86_64-linux.default.drvPath` closure count and pattern counts (`stage0`, `mes-0`, `tinycc`, `gcc-16.2.0`, `glibc-2.44`, `python3`, `perl-5`, `bison-3`, `gnumake`) after each change and update chains `[1]`–`[4]` here.

## Updated `finix-shell.drv` Closure Snapshot (2026-11-30)

- **Target**: `.#devShells.x86_64-linux.default.drvPath` (`/nix/store/6migp3ilksgwajzys7cbjg7gd24wvvvf-finix-shell.drv`)
- **Total closure `.drv` count**: `1286`
- **Pattern counts**: `stage0` (`1`), `mes-0` (`3`), `tinycc` (`61`), `gcc-16.2.0` (`6`), `glibc-2.44` (`5`), `python3` (`59`), `perl-5` (`6`), `bison-3` (`6`), `gnumake` (`7`)
- **Filtered closure referrers**: Both `python3-minimal-3.14.10.drv` and `glibc-2.44.tar.xz.drv` appear inside `finix-shell.drv` via `stdenv-linux-no-cc.drv` / `stdenv-linux.drv` (and `bootstrap-stage0`..`4` / `xgcc` stages for `glibc-2.44.tar.xz.drv`), propagating into `dash-0.5.13.5.drv` and `sbase-0-unstable-2025-09-19.drv` build `.drv` inputs.

## `builderBin` (`sbaseDirect`) Closure Comparison (2026-11-30)

- **Derivation**: `sbaseDirect.drvPath` (`mk-tcc-pkg.nix` with `builderBin = "${fPkgs.dash}/bin/dash"`, `make = pkgs.gnumake`, `src = fPkgs.sbase.src`)
- **Total closure `.drv` count**: `1287` (`+1` over `1286`-`.drv` `finix-shell.drv` baseline)
- **Pattern counts**: `stage0` (`1`), `mes-0` (`3`), `tinycc` (`61`), `gcc-16.2.0` (`6`), `glibc-2.44` (`5`), `python3` (`59`), `perl-5` (`6`), `bison-3` (`6`), `gnumake` (`8`)
- **Takeaway**: `builderBin` avoids adding extra `stdenvNoCC` hook layers on top of `sbaseDirect`, while `python3` (`59`) and `glibc-2.44` (`5`) remain present via existing `fPkgs.dash` / `fPkgs.sbase` inputs until those base inputs themselves are built without `stdenvNoCC`.

## `tcc-musl-leaf-probe` Benchmark (2026-11-30)

- **Derivation**: `/nix/store/bsfks2dcaffw71mvdx7hwn0c6rr909k2-tcc-musl-leaf-probe.drv` (`builtins.derivation` using `tinycc-musl` + `musl` directly)
- **Total closure `.drv` count**: `284` (`-1002` vs `1286`-`.drv` `finix-shell.drv` baseline)
- **Pattern counts**: `stage0` (`1`), `mes-0` (`3`), `tinycc` (`44`), `gcc-16.2.0` (`0`), `glibc-2.44` (`0`), `python3` (`0`), `perl-5` (`0`), `bison-3` (`0`), `gnumake` (`3`)
- **Takeaway**: Confirms `glibc-2.44`, `python3`, `gcc-16.2.0`, `perl-5`, and `bison-3` drop to `0` when bypassing `stdenvNoCC` and `stdenvNoCC`-built `fPkgs` inputs (`dash`/`sbase`).

## `dash-0.5.13.5-raw` (`builtins.toFile` + `env`) Closure Snapshot (2026-11-30)

- **Derivation**: `/nix/store/2p1z8vnshkx4wvj7sn3gj54jamw0v9lk-dash-0.5.13.5-raw.drv` (`builtins.derivation` using `tinycc-musl` + `bootMusl` + `minimal-bootstrap.bash` + `pkgs` build tools)
- **Total closure `.drv` count**: `808` (`-478` vs `1286`-`.drv` `finix-shell.drv` baseline; `+524` vs `284`-`.drv` `tcc-musl-leaf-probe.drv`)
- **Pattern counts**: `stage0` (`1`), `mes-0` (`3`), `tinycc` (`61`), `gcc-16.2.0` (`6`), `glibc-2.44` (`4`), `python3` (`1`), `perl-5` (`6`), `bison-3` (`4`), `gnumake` (`8`)
- **Takeaway**: Bypassing `stdenvNoCC` / `fPkgs.dash` drops `python3` from `59` to `1` and `glibc-2.44` from `5` to `4`, while `pkgs.*` tools in `TOOL_PATH` still account for the remaining `gcc-16.2.0` (`6`) and `glibc-2.44` (`4`) requisites.

## `dash-0.5.13.5-builtins-fetch` Closure Snapshot (2026-11-30)

- **Derivation**: `/nix/store/zv1rv0ld7j5xdnm70w626562ad2mc4nh-dash-0.5.13.5-builtins-fetch.drv` (`builtins.derivation` with `builtins.fetchurl`, `tinycc-musl`, `bootMusl`, `minimal-bootstrap.bash` + `mb.*` tools)
- **Total closure `.drv` count**: `286` (`-1000` vs `1286`-`.drv` `finix-shell.drv` baseline; `-495` vs `781`-`.drv` `dash-0.5.13.5-mb.drv`; `+2` vs `284`-`.drv` `tcc-musl-leaf-probe.drv`)
- **Pattern counts**: `stage0` (`1`), `mes-0` (`3`), `tinycc` (`44`), `gcc-16.2.0` (`0`), `glibc-2.44` (`0`), `python3` (`0`), `perl-5` (`0`), `bison-3` (`0`), `gnumake` (`3`), `curl` (`0`)
- **Takeaway**: Using `builtins.fetchurl` instead of `pkgs.fetchurl` (`fPkgs.dash.src`) removes the `curl`/`glibc-2.44`/`gcc-16.2.0`/`python3` chain, bringing `dash` within 2 `.drv`s of the `284`-`.drv` leaf probe.
