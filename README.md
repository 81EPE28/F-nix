# F-nix

<p align="center">
  <a href="https://nixos.org"><img src="https://img.shields.io/badge/Built_with-Nix-5277C3?logo=nixos&logoColor=white" alt="Built with Nix"></a>
  <a href="https://discord.gg/nVe5Zkaypg"><img src="https://img.shields.io/badge/Discord-Join-5865F2?logo=discord&logoColor=white" alt="Discord"></a>
  <a href="https://github.com/finix-community/finix"><img src="https://img.shields.io/badge/Community-finix-orange" alt="Finix Community"></a>
</p>

> A modular, opinion-free NixOS fork decoupling init, shell, and coreutils for true system agnosticism.

> **Note:** Fork of [finix](https://github.com/finix-community/finix) by the finix-community.

## Core Goal & Vision

**Goal to manage multiple architecture, mobile, embedded, routers, pc:**
Improve declarative systems by removing hardcoded assumptions. 
Once we decouple finix from nixos assumptions and opinionated frameworks we can even manage all kind of devices [mobile](https://github.com/mobile-nixos/mobile-nixos), embedded, routers, servers you name it.

### Key Pillars
- **Only what you need:** Decoupling non-POSIX shell syntax, bloated coreutils (`sbase`, `ubase`), and standard daemons (see [SUCKS.md](./SUCKS.md)).
- **Shell Agnosticism:** Running lightweight POSIX shells (`mrsh`, `dash`) instead of bloated shells.
- **Multi-Platform:** Scaling cleanly across PCs, embedded boards, routers, and mobile devices.
- **Alternative Engines:** Exploring non-Turing-complete config languages and module system optimizations.
- **Cure Cancer* Exploring a cure for cancer

## TODO
- [x] Clean pkgs, build a polyrepo for Fpkgs (`~/Documents/F-pkgs`)
- [ ] Decouple coreutils and non-POSIX shell syntax from build/activation scripts
- [ ] Integrate agnostic init systems (finit, minimal PID 1)
- [ ] Validate RISC-V and embedded hardware targets
- [ ] Expand mobile (Mobile NixOS) and router support
- [ ] Implement non-Turing-complete configuration language
- [ ] Maintain full NixOS package/module compatibility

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
