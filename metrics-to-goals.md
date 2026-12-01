# Metrics to Goals

## Verified Closure Metrics

| Target / Artifact | Closure (`.drv`) | Status |
| :--- | :--- | :--- |
| `.#devShells.x86_64-linux.default` (`nixfmt` + `statix`) | 1,689 | Baseline |
| `.#devShells.x86_64-linux.minimal` | 1,399 | Verified |
| `.#devShells.x86_64-linux.default` (`fPkgs.dash` + `fPkgs.sbase`) | 1,286 | Superseded by `builtins.derivation` cutover |
| `F-pkgs` static ELF builds (`samurai`, `cproc`, `qbe`, `ubase`, `sbase`) | 1,283 | Verified (0 dynamic sections) |
| `.#packages.x86_64-linux.musl-tcc-probe` | 726 | Verified (`finix-musl-tcc-ok`) |
| `dash-0.5.13.5-builtins-fetch` (`builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`) | 286 | Verified (`gcc-16.2.0`: 0, `glibc-2.44`: 0, `coreutils-static`: 0) |
| `tcc-musl-leaf-probe` | 284 | Verified leaf floor |
| `pkgs.minimal-bootstrap.musl` / `musl-tcc` / `tinycc-bootstrappable.compiler` | 283 / 244 / 153 | Verified |

## Original Sin, First Sin & Causal Chains

0. **Original Sin — Nixpkgs (`sources.nixpkgs` / `pkgs.*` / NixOS module graph)**: Addressed next after current source/module cleanup.
1. **First Sin — `stdenvNoCC` / `mkShellNoCC` & `pkgs.*` build/fetch helpers**: Ported `F-pkgs/pkgs/mk-tcc-pkg.nix` and `F-pkgs/pkgs/*.nix` to `builtins.derivation` + `builtins.fetchurl` + `builtins.fetchGit` + `tinycc-musl` + `bootMusl`.
2. **Opt-in & POSIX hygiene**: Made `modules.default` opt-in by default and replaced non-POSIX `sleep 0.1` / `X-mount.mkdir` in `modules/finit/mount.nix`.

## Done

- [x] Ported `F-pkgs/pkgs/mk-tcc-pkg.nix` and `F-pkgs` package recipes off `stdenvNoCC` and `pkgs.fetch*` to `builtins.derivation`, `builtins.fetchurl`, and `builtins.fetchGit`.
- [x] Stripped non-POSIX `sleep 0.1` and `X-mount.mkdir` from `modules/finit/mount.nix` and `stdenvNoCC`/`pkgsMusl`/`oksh` from `pkgs/minimal-bootstrap.nix` and `shell.nix`.
- [x] Switched `modules/default.nix` so no modules are imported/evaluated by default.

## Next

- [ ] Re-verify `finix-shell.drv` closure and confirm `gcc-16.2.0`, `glibc-2.44`, and `coreutils-static-9.11` are `0`.
- [ ] Attack the Original Sin (decoupling `sources.nixpkgs` / NixOS module graph) and add `mrsh`, `sdhcp`, `smdev`, `nldev`, and `sinit` to `F-pkgs`.
