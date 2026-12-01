# Metrics to Goals

## Verified Closure Metrics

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

## Original Sin, First Sin & Causal Chains

0. **Original Sin — Nixpkgs (`sources.nixpkgs` / `pkgs.*` / NixOS module graph)**: The root source of heavyweight toolchains, shell/fetch helpers, FHS/systemd assumptions, and default bloat—to be fixed right after the current source/module cleanup.
1. **First Sin — `stdenvNoCC` / `mkShellNoCC` & `pkgs.*` build/fetch helpers**: Anchors derivations to Nixpkgs setup hooks and bootstrap toolchains.
2. **`finix-shell.drv` -> `dash-0.5.13.5.drv` (`F-pkgs`) -> `stdenv-linux-no-cc.drv`**: Pulls `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` into the `1,286`-`.drv` closure.
3. **`mk-tcc-pkg.nix` (`stdenvNoCC` + `pkgs.gnumake` + `pkgs.fetchurl`)**: Propagates `python3`, `gcc-16.2.0`, `glibc-2.44`, `gnumake`, `perl-5`, and `bison-3` until replaced by `builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`.

## Software That Sucks -> Replacement Audit (`F-nix` & `F-pkgs`)

| Software That Sucks (Found in Tree) | Where It Lives | Replacement / Action |
| :--- | :--- | :--- |
| `stdenv` / `stdenvNoCC` / `mkShellNoCC` | `F-pkgs/pkgs/mk-tcc-pkg.nix`, `pkgs/minimal-bootstrap.nix`, `pkgs/finix-setup/default.nix`, `modules/system/activation/default.nix`, `modules/programs/sdhcp/default.nix` | Replace with `builtins.derivation` + `tinycc-musl` + `bootMusl` (`mkTccPkg`) |
| `pkgs.fetchgit` / `pkgs.fetchurl` | `F-pkgs/default.nix`, `F-pkgs/pkgs/*.nix`, `modules/programs/sdhcp/default.nix` | Replace with `builtins.fetchurl` / `builtins.fetchGit` |
| `pkgs.pkgsMusl` / `pkgs.pkgsStatic` | `pkgs/minimal-bootstrap.nix`, `modules/security/wrappers/default.nix` | Replace with `tccCompiler` + `tccLibs` + `bootMusl` (`284`-`.drv` floor) |
| `pkgs.runtimeShell` / `writeShellScript` / `writeShellApplication` (`bash`) | `shell.nix`, `modules/system/activation/default.nix`, `switchable-system.nix`, `modules/programs/modprobe/default.nix`, `modules/providers/bootloader/default.nix`, `modules/security/wrappers/default.nix` | Replace with `config.programs.sh.package` (`dash` / `mrsh`) and `builtins.derivation` |
| `pkgs.oksh` | `pkgs/minimal-bootstrap.nix` | Replace with `fPkgs.dash` / `fPkgs.mrsh` |
| `pkgs.busybox` | `modules/boot/initrd.nix` | Replace with `fPkgs.sbase` + `fPkgs.ubase` + `fPkgs.dash` |
| `GNU coreutils` / `util-linux` flags (`mktemp -d -p`, `mv -T`, `X-mount.mkdir`, fractional `sleep 0.1`) | `modules/security/wrappers/default.nix`, `modules/finit/mount.nix`, `modules/finit/initrd.nix` | Replace with POSIX `mkdir -p` / `mv` / integer `sleep` + `sbase`/`ubase` |
| `pkgs.gnumake` | `F-pkgs/pkgs/mk-tcc-pkg.nix` | Replace with `samurai` / POSIX `make` (`pdpmake` / `bmake` / `mk`) |
| `pkgs.shadow` (PAM/glibc) & default `shadow` shell | `modules/programs/shadow/default.nix`, `modules/users/options.nix` | Make opt-in (`default = false`), default user shell to `config.programs.sh.package`, replace with `crypt(3)` / `doas` |
| `pkgs.userborn` (Rust) | `modules/users/default.nix` | Replace with POSIX `awk`/shell or static C `/etc/{passwd,shadow,group}` writer |
| `pkgs.procps` (`sysctl`) | `modules/boot/sysctl.nix` | Write directly to `/proc/sys/...` or use `ubase` `sysctl` |
| `pkgs.nettools` (`hostname`) & `pkgs.getent` | `modules/system/activation/default.nix` | Replace with `sbase` `hostname` and POSIX `/etc/passwd` lookup |
| `pkgs.gzip` (forced in `finit.path`) | `modules/finit/default.nix` | Drop from default `finit.path` (make opt-in) |
| `pkgs.jq` & `pkgs.bootspec` (Cuelang/Go) | `modules/system/activation/switchable-system.nix`, `modules/boot/bootspec.nix` | Replace JSON diff with POSIX `awk`/`cmp` and make `bootspec` opt-in (`default = false`) |
| `pkgs.nixos-firewall-tool` (Perl/systemd) | `modules/providers/firewall/default.nix` | Drop; use `nft`/`iptables` rules directly via `finit` |
| `pkgs.kmod` + Ubuntu/Debian blacklists (forced default) | `modules/programs/modprobe/default.nix` | Make opt-in (`default = false`) and strip distro blacklists |
| `pkgs.iana-etc` & `pkgs.cacert.p11kit` (forced defaults) | `modules/networking/default.nix`, `modules/nixos/ca.nix` | Make opt-in (`default = false`) |
| `pkgs.iw` / `pkgs.dropbear` / `sdhcp` built inline in `F-nix` | `modules/services.nix`, `modules/programs/sdhcp/default.nix` | Move package builds to `F-pkgs` (`mkTccPkg`) |
| Eager module evaluation & legacy `ids.nix` (`messagebus`, `polkituser`, `systemd-journal`, `networkmanager`, `gdm`, `pulseaudio`, `pipewire`) | `modules/default.nix`, `modules/nixos/ids.nix` | Make modules opt-in (profile-driven) and trim `ids.nix` to core system IDs |
| Pre-finit-v5 compat aliases & decorative Nix boilerplate (`runHook`, `statix.toml`) | `modules/finit/options.nix`, `modules/finit/tty.nix`, `pkgs/finix-setup/default.nix`, `statix.toml` | Delete unused compat aliases, `runHook` wrappers, and `statix.toml` |

## Done

- [x] Audited `.#devShells.x86_64-linux.default` (`1,689` -> `1,286` `.drv`s) and traced `gcc-16.2.0.drv`, `glibc-2.44.drv`, and `coreutils-static-9.11.drv` via `nix why-depends --derivation` to `dash-0.5.13.5.drv -> stdenv-linux-no-cc.drv`.
- [x] Verified static `musl` builds in `F-pkgs` (`sbase`, `ubase`, `samurai`, `qbe`, `cproc`) and `286`-`.drv` `dash-0.5.13.5-builtins-fetch` with zero `gcc-16.2.0` or `glibc-2.44`.
- [x] Replaced non-POSIX shell tests in `modules/boot/default.nix` and `modules/finit/switch-to-configuration.sh`, and gated `mount`/`umount` wrappers in `modules/security/wrappers/default.nix` on `pkgs ? ubase`.
- [x] Removed `nixfmt`/`statix`, `glibc` `/etc/rpc`, `info`/`policycoreutils` notes, and `IDEAS.md` (folded opt-in default modules into `README.md`).
- [x] Audited full `F-nix` and `F-pkgs` trees for software that sucks and renamed `progress.md` -> `metrics-to-goals.md`.

## Next

- [ ] Clean current source/module files in `F-nix` and `F-pkgs` (First Sin, non-POSIX flags, opt-in defaults, and decorative code).
- [ ] Address the Original Sin (Nixpkgs/NixOS dependency graph) right after current source cleanup, then re-check closures.
- [ ] Move `sdhcp` to `F-pkgs` and add `mrsh`, `smdev`, `nldev`, and `sinit` as static `musl` packages.
