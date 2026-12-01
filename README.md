# F-nix

<p align="center">
  <a href="https://nixos.org"><img src="https://img.shields.io/badge/Built_with-Nix-5277C3?logo=nixos&logoColor=white" alt="Built with Nix"></a>
  <a href="https://discord.gg/nVe5Zkaypg"><img src="https://img.shields.io/badge/Discord-Join-5865F2?logo=discord&logoColor=white" alt="Discord"></a>
  <a href="https://github.com/finix-community/finix"><img src="https://img.shields.io/badge/Community-finix-orange" alt="Finix Community"></a>
</p>

> A modular, opinion-free NixOS fork decoupling init, shell, and coreutils for true system agnosticism.

> **Note:** Fork of [finix](https://github.com/finix-community/finix) by the finix-community.

## Core Goal & Vision

**Goal:** Minimal, decoupled NixOS-derived system modules (`x86_64-linux` first) with zero default bloat, no hardcoded assumptions, and no modules evaluated by default so the system stays lightweight, unopinionated, and profile-driven.

### Key Pillars
- **Opt-in only:** Pull nothing by default (no forced `docs/`, `fonts/`, or NixOS compat bloat) and evaluate no modules by default so users configure primarily via profiles; see [SUCKS.md](./SUCKS.md).
- **Polyrepo & less code:** Keep standalone packages/helpers in `F-pkgs` and system/init decoupling in `F-nix`.
- **POSIX shell focus:** Avoid hardcoding `bash`; target `dash` first for fast builds.
- **Target focus:** `x86_64-linux` first; expand to other architectures and devices later.

## TODO
- [x] Clean pkgs, build a polyrepo for Fpkgs (`F-pkgs`)
- [ ] Remove `pkgs.runtimeShell` (`bash`) and `stdenvNoCC` coupling via `F-pkgs` (`dash` first)
- [ ] Drop/decouple unused NixOS/font/doc/compat bloat
- [ ] Integrate minimal init/service modules (`finit`, `sinit`, `sdhcp`)
- [ ] Future: multi-arch (`aarch64-linux`, RISC-V), mobile, routers, and non-Turing-complete config exploration

*(Also mirrored on Tangled and IPFS.)*

### In honor of the fallen soldiers
- [sigil](https://git.sr.ht/~ehmry/sigil) — Nix-based OS experiment with genode by ehmry.

### Honorific mentions
- [microvm.nix](https://github.com/microvm-nix/microvm.nix) — Declarative NixOS microVMs running on lightweight hypervisors.
- [micro-finix](https://github.com/TinHead/micro-finix) — Ultra-minimal, stripped-down finix system configuration by TinHead.
- [sixos](https://codeberg.org/amjoseph/sixos/commits/branch/master) — Nix-based OS with infuse by amjoseph.
- [solnix](https://codeberg.org/solnix) — Alternative, opinionated minimalist Nix-based operating system effort.
- [nixbsd](https://github.com/nix-community/nixbsd) — NixOS module system ported to run natively on FreeBSD.
- [slam](https://worker.informatics.coop/slam/) — Lineage timeline and ecosystem overview of non-systemd Nix systems (Spectrum, Liminix, finix, and peers).
