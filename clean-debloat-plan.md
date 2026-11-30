# Finix Clean Debloat Plan

## 1. Repository Boundaries
- **`F-nix`**: Core OS modules (`finit`, `sbase`, `sh`, `sdhcp`, `mdevd`, `getty`, `nix-daemon`), `without-systemd.nix`, and minimal setup/probe helpers (`pkgs/finix-setup`, `pkgs/minimal-bootstrap.nix`).
- **`F-pkgs`**: Standalone static package derivations (`sbase`, `ubase`, `qbe`, `cproc`, `samurai`, `dash`/`mrsh`) and `lon.nix`/`lon.lock` pins; reuse `pkgsStatic` where `nixpkgs` already packages a tool cleanly.
- **`Fnixos`**: System profiles and concrete machine configurations that assemble `F-nix` modules and `F-pkgs` packages.

## 2. Step-by-Step Sin Removal Order
1. **Drop bloat from default/minimal targets**: Exclude `systemd`, `NetworkManager`, heavy D-Bus stacks, `vi`/`vim`/`neovim`, `emacs`, and unnecessary `curses` dependencies; treat `oksh` as skeptical in favor of `dash` or `mrsh`.
2. **Enforce POSIX `sh` and minimal utilities**: Audit scripts and modules for `sh`isms and GNU `coreutils` assumptions; favor `dash`, `sbase`, and `ubase`.
3. **Keep closures minimal**: Avoid `gcc`, `glibc`, `llvm`, `rustc`, `python3`, `cmake`, and `meson` in minimal shells and probes.
4. **Transition input layer cleanly**: Keep `lon.nix`/`lon.lock` working now, then adopt `nixtamal` once boundaries and closures are verified.

## 3. Verification Standard (No Guessing)
- Static ELF check: `readelf -d <binary>` (confirm no dynamic section).
- Closure check: `nix-store -qR <drvPath>` and `nix why-depends --derivation <drvPath> <target>`.
- Log only verified commits, hashes, and results in `remember-not-guess.md`.
