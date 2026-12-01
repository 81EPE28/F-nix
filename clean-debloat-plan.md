# Finix Clean Debloat Plan

## 1. Repository Boundaries
- **`F-nix`**: Core OS modules (`finit`, `sbase`, `sh`, `sdhcp`, `mdevd`, `getty`, `nix-daemon`), `without-systemd.nix`, and minimal setup/probe helpers (`pkgs/finix-setup`, `pkgs/minimal-bootstrap.nix`).
- **`F-pkgs`**: Standalone static package derivations (`sbase`, `ubase`, `qbe`, `cproc`, `samurai`, `mrsh`) and `lon.nix`/`lon.lock` pins; reuse `pkgsStatic` where `nixpkgs` already packages a tool cleanly.
- **`Fnixos`**: System profiles and concrete machine configurations that assemble `F-nix` modules and `F-pkgs` packages.

## 2. Step-by-Step Sin Removal Order
1. **Drop bloat from default/minimal targets**: Exclude `systemd`, `NetworkManager`, heavy D-Bus stacks, `vi`/`vim`/`neovim`, `emacs`, and unnecessary `curses` dependencies; treat `oksh` as skeptical in favor of `mrsh`.
2. **Enforce POSIX `sh` and minimal utilities**: Audit scripts and modules for `sh`isms and GNU `coreutils` assumptions; favor `sbase`, and `ubase`.
3. **Keep closures minimal**: Avoid `gcc`, `glibc`, `llvm`, `rustc`, `python3`, `cmake`, and `meson` in minimal shells and probes.
4. **Transition input layer cleanly**: Keep `lon.nix`/`lon.lock` working now, then adopt `nixtamal` once boundaries and closures are verified.

## 3. Verification Standard (No Guessing)
- Static ELF check: `readelf -d <binary>` (confirm no dynamic section).
- Closure check: `nix-store -qR <drvPath>` and `nix why-depends --derivation <drvPath> <target>`.
- Log only verified commits, hashes, and results in `remember-not-guess.md`.

## 4. Reality-Check Log (2026-11-30)
- `setup-etc.sh` & `switch-to-configuration.sh`: Verified both pass `POSIX sh -n` cleanly (`posix-scripts-ok`) after fixing the nested heredoc truncation in `switch-to-configuration.sh`.
- `security/wrappers/default.nix`: Identified `pkgs.srcOnly pkgs.glibc` (`sysdeps/generic/unsecvars.h`) as a remaining `glibc` source pull in wrapper builds.
- `F-pkgs`: Verified clean git status and `.drvPath` evaluation for POSIX `sh` and `sbase`.

## 4. Reality-Check Log (2026-11-30)
- `setup-etc.sh` & `switch-to-configuration.sh`: Verified both pass `POSIX sh -n` cleanly (`posix-scripts-ok`) after fixing the nested heredoc truncation in `switch-to-configuration.sh`.
- `security/wrappers/default.nix`: Identified `pkgs.srcOnly pkgs.glibc` (`sysdeps/generic/unsecvars.h`) as a remaining `glibc` source pull in wrapper builds.
- `F-pkgs`: Verified clean git status and `.drvPath` evaluation for POSIX `sh` and `sbase`.
- `security/wrappers`: Inlined `UNSECURE_ENVVARS` in `wrapper.c` and removed `pkgs.srcOnly pkgs.glibc` + `unsecvars` from `default.nix` and `wrapper.nix`.
- `programs/sbase`: Removed duplicate `package.nix` in `F-nix` and defaulted `programs.sbase.package` to `pkgs.sbase`.
- `system/nixos-compat.nix`: Replaced `writeShellScriptBin` (`sh`) on `systemd-tmpfiles` shim with `writeTextFile` + `lib.getExe config.programs.sh.package`.
- `environment/etc/default.nix` & `modules/default.nix`: Confirmed `etc` activation uses `config.programs.sh.package` and default module list stays minimal; removed leftover systemd comment in `etc/default.nix`.
- `shell agnosticism`: Removed standalone shell name references across `F-nix` docs/modules so `modules/programs/sh/default.nix` remains the single default selection point.
