# Finix Ideal Suckless Software Stack

This document defines the target minimalist, statically linked, suckless and `cat-v`-aligned software stack for **Finix**, pairing small auditable tools with Nix expressions in this repository (`flake.nix`, `lon.nix`, `modules/`, `overlays/`, and `pkgs/`).

## Guiding Principles

- **Static linking by default**: Prefer static binaries (`-static`) and small C libraries (`musl`, `bearssl`, `monocypher`) to avoid runtime library skew and dynamic linker bloat.
- **Small, readable C codebases**: Favor clean C99/C11 and POSIX tools over heavy C++, Rust, Haskell, or Python build/runtime dependencies.
- **Explicit minimal closures**: Build with `stdenvNoCC`, `builtins.derivation`, `pkgsMusl`, and `minimal-bootstrap` (`tinycc-musl`) rather than pulling full GNU/LLVM/GHC/Rust toolchains by default.
- **Decoupled system plumbing**: Keep `finit`, `mdevd`, `sdhcp`, `sbase`, and `dash` first-class while keeping systemd, heavy D-Bus/logind stacks, and GNU coreutils optional or excluded.

## Target Software Stack

| Layer | Replace / Avoid | Finix Ideal Choice | Notes / Current Repo Status |
| :--- | :--- | :--- | :--- |
| **C Standard Library** | `glibc` | `musl` (`pkgsMusl`) | Static-friendly libc; avoids locale/NSS bloat |
| **Compilers & Backend** | `gcc`, `clang`, `llvm` | `tinycc` (`tinycc-musl`), `qbe`, `cproc` | Fast minimal C compilation without C++ compilers |
<<<<<<< HEAD
| **Shell (`/bin/sh`)** | `bash`, `zsh`, `csh` | `oksh`, `dash` | `modules/programs/sh` supports shell selection |
=======
| **Shell (`/bin/sh`)** | `sh`, `zsh`, `csh` | `dash`, `mrsh` | `modules/programs/sh` supports shell selection |
>>>>>>> c5ac3e0 (finit/activation: use POSIX sh and default to dash)
| **Core Utilities** | GNU `coreutils`, `findutils`, `diffutils`, `sed`, `grep`, `gawk` | `sbase` | `modules/programs/sbase` already present in repo |
| **System Utilities** | `util-linux`, `procps` | `ubase`, `util-linux-minimal` | Minimal mount/device/process utilities |
| **Build Systems** | `cmake`, `meson`, `ninja`, autotools | `samurai`, POSIX `make` / `mk` | Fast C99 build orchestration without Python/C++ |
| **Parser Generator** | `bison` | `byacc` | Lightweight yacc implementation |
| **Compression** | heavy multi-format chains | `pigz`, `lzip`, `xz-embedded`, `miniz` | Compact compression/decompression tools |
| **TLS & Crypto** | `openssl`, `gmp` | `bearssl`, `monocypher`, `libressl` | Compact crypto and TLS footprint |
| **Init & Supervision** | `systemd`, `sysvinit` | `finit`, `sinit` + `perp` | `modules/finit` and `overlays/without-systemd.nix` |
| **Device Manager** | `udev` | `mdevd`, `libudev-zero` | `modules/services/mdevd` already in repo |
| **DHCP & DNS** | `dhclient`, `dhcpcd`, `NetworkManager` | `sdhcp`, `openresolv` | `modules/programs/sdhcp` and `openresolv` in repo |
| **Text Editors** | `vim` (bloated), `emacs`, `nano` | `ed`, `vis`, `neatvi`, `mg`, `acme` / `sam` | Modal/line/Plan 9 editors without heavy runtimes |
| **Docs & Manpages** | `texinfo`, `info`, heavy HTML | `mandoc` (`roff` / `mdoc`) | Concise manpages and plain text |
| **Display & X11 / Wayland** | heavy desktop suites, `Xorg` bloat | `dwm`, `st`, `dmenu`, `velox`, `surf` / `netsurf` | Minimal windowing, terminal, and web tools |
| **Daemons & Net Tools** | bloated web/mail/chat daemons | `quark`, `darkhttpd`, `ii`, `sfeed` | Small single-purpose network and feed tools |

## Implementation Plan in `~/Documents/F-nix`

1. **Keep bootstrap probes isolated in `pkgs/`**: Use `pkgs.minimal-bootstrap.tinycc-musl.compiler`, `pkgs.minimal-bootstrap.tinycc-musl.libs`, and `pkgs.pkgsMusl.musl` with `stdenvNoCC` (as in `pkgs/minimal-bootstrap.nix`) to validate minimal static builds.
2. **Add `qbe` and `cproc` derivations under `pkgs/`**: Package `qbe` and `cproc` cleanly so C11 -> QBE -> native static binaries can be built without `gcc` or `llvm`.
<<<<<<< HEAD
3. **Expose minimal shells and package sets**: Add opt-in minimal shells/packages in `flake.nix` / `shell.nix` containing `sbase`, `oksh`, `samurai`, and `tinycc-musl` while keeping existing outputs working.
4. **Audit and decouple modules**: Check `modules/` and `tests/` for accidental `bash`, GNU `coreutils`, or `glibc` assumptions, and use `nix-store -qR` plus `nix why-depends --derivation` to verify unwanted toolchains stay out of minimal closures.
=======
3. **Expose minimal shells and package sets**: Add opt-in minimal shells/packages in `flake.nix` / `shell.nix` containing `sbase`, `dash`, `samurai`, and `tinycc-musl` while keeping existing outputs working.
4. **Audit and decouple modules**: Check `modules/` and `tests/` for accidental `sh`, GNU `coreutils`, or `glibc` assumptions, and use `nix-store -qR` plus `nix why-depends --derivation` to verify unwanted toolchains stay out of minimal closures.
>>>>>>> c5ac3e0 (finit/activation: use POSIX sh and default to dash)
