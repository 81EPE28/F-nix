# Finix Minimal Bootstrap Progress

## Verified Metrics

| Target / Artifact | Closure (`.drv`) | Status |
| :--- | :--- | :--- |
| `.#devShells.x86_64-linux.default` (`nixfmt` + `statix`) | 1,689 | Baseline |
| `.#devShells.x86_64-linux.minimal` | 1,399 | Verified |
| `.#devShells.x86_64-linux.default` (`fPkgs.dash` + `fPkgs.sbase`) | 1,286 | Current (`stdenv-linux-no-cc.drv` via `fPkgs.dash`) |
| `F-pkgs` static ELF builds (`samurai`, `cproc`, `qbe`, `ubase`, `sbase`) | 1,283 | Verified (0 dynamic sections) |
| `.#packages.x86_64-linux.musl-tcc-probe` | 726 | Verified (`finix-musl-tcc-ok`) |
| `dash-0.5.13.5-builtins-fetch` (`builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`) | 286 | Verified (`gcc-16.2.0`: 0, `glibc-2.44`: 0, `coreutils-static`: 0) |
| `tcc-musl-leaf-probe` | 284 | Verified leaf floor |
| `pkgs.minimal-bootstrap.musl` / `musl-tcc` / `tinycc-bootstrappable.compiler` | 283 / 244 / 153 | Verified |

## First Sin & Causal Chains

1. **First Sin — `stdenvNoCC` / `mkShellNoCC` & `pkgs.*` build/fetch helpers**: Anchors derivations to Nixpkgs setup hooks and bootstrap toolchains.
2. **`finix-shell.drv` -> `dash-0.5.13.5.drv` (`F-pkgs`) -> `stdenv-linux-no-cc.drv`**: Pulls `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` into the `1,286`-`.drv` closure.
3. **`mk-tcc-pkg.nix` (`stdenvNoCC` + `pkgs.gnumake` + `pkgs.fetchurl`)**: Propagates `python3`, `gcc-16.2.0`, `glibc-2.44`, `gnumake`, `perl-5`, and `bison-3` until replaced by `builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`.

## Done

- [x] Audited `.#devShells.x86_64-linux.default` (`1,689` -> `1,286` `.drv`s) and traced `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` via `nix why-depends --derivation` to `dash-0.5.13.5.drv -> stdenv-linux-no-cc.drv`.
- [x] Verified static `musl` builds in `F-pkgs` (`sbase`, `ubase`, `samurai`, `qbe`, `cproc`) and `286`-`.drv` `dash-0.5.13.5-builtins-fetch` with zero `gcc-16.2.0` or `glibc-2.44`.
- [x] Replaced non-POSIX shell tests in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`, and gated `mount`/`umount` wrappers in `modules/security/wrappers/default.nix` on `pkgs ? ubase`.
- [x] Removed `nixfmt`/`statix`, `glibc` `/etc/rpc`, `info`/`policycoreutils` notes, and `IDEAS.md` (folded opt-in default modules into `README.md`).
- [x] Set `81EPE28/F-nix` visibility to `public` and rebased/pushed `main`.

## Next

- [ ] Port `F-pkgs/pkgs/mk-tcc-pkg.nix` and `F-pkgs/pkgs/dash.nix` off `stdenvNoCC` / `pkgs.gnumake` / `pkgs.fetchurl` to `builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`, then re-check `finix-shell.drv`.
- [ ] Purge remaining software that sucks (`gnumake`, `GNU coreutils`/`util-linux`, `PAM`/`sudo`/`polkit`, `mdevd`/`skalibs`, `D-Bus`) and add `mrsh`, `sdhcp`, `smdev`, `nldev`, and `sinit` to `F-pkgs`.
