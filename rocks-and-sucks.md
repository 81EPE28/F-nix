# Finix — Software That Rocks vs. Software That Sucks (Harmful)

Prioritize decades of known computer science research and proven, useful software over novelty and rewrites.

References:
- Rocks: https://suckless.org/rocks/
- Sucks: https://suckless.org/sucks/
- Harmful: https://harmful.cat-v.org/
- Coupling (computer programming): https://en.wikipedia.org/wiki/Coupling_(computer_programming)
- Cohesion (computer science): https://en.wikipedia.org/wiki/Cohesion_(computer_science)
- Dependent type: https://en.wikipedia.org/wiki/Dependent_type
- Region-based memory management: https://en.wikipedia.org/wiki/Region-based_memory_management
- The Unix Programming Environment (Kernighan & Pike): https://en.wikipedia.org/wiki/The_Unix_Programming_Environment
- Types and Programming Languages (Pierce): https://en.wikipedia.org/wiki/Types_and_Programming_Languages

## Software That Sucks (and Is Considered Harmful)

- **Editors**: `vi`, `vim`, `neovim`, `emacs`, `nano` — bloated feature sets, modal/plugin complexity, or heavy runtimes (`emacs` Lisp environment) compared to focused editors (`ed`, `neatvi`, `sam`, `acme`).
- **Shells & Scripting**: non-POSIX shells (`zsh`, `csh`) — non-POSIX extensions, non-POSIX shell tests, and heavy runtime baggage compared to POSIX `sh` (`mrsh`).
- **Toolchain & Core/System Utils**: `gcc`, `glibc`, `llvm`, `rust`, `rustc`, `python3`, `cmake`, `meson`, `autotools`, GNU `coreutils`, `findutils`, `diffutils`, `sed`, `grep`, `gawk`, `bison` — large closures, `glibc` NSS/locale bloat, and heavy build/runtime chains compared to `musl`, `tinycc` (`tinycc-musl`), `qbe`, `cproc`, `sbase`, `ubase`, `samurai`, and `byacc`.
- **Init, Device, Network & Desktop Bloat**: `systemd`, `sysvinit`, `udev`, `NetworkManager`, `dhclient`, `dhcpcd`, heavy `D-Bus` stacks, `ncurses` (where plain stdio suffices), and bloated desktop/browser stacks — monolithic coupling instead of `finit`, `sinit`, `mdevd`, `sdhcp`, `openresolv`, `dwm`, `st`, `dmenu`, `quark`, and `darkhttpd`.
- **Harmful Software & Architecture Patterns (`cat-v`)**: Excessive locales, XML/YAML configuration bloat, security theater, and non-orthogonal monolithic daemons.

## Software I'm Skeptical About (Use Only If Forced)

- **`rust`**: If you want to argue about safety, Rust is crushed by functional languages (Haskell, OCaml, F*, ReasonML, Scala, Elm) and especially dependent type systems (Idris, Lean4, Coq, Isabelle); if you want to argue performance, SIMD and tight loops are better in C, and bespoke data structures cannot be modeled cleanly with regions or low-level linked lists or arenas.

- **`oksh` / `mksh`**: Carries legacy KornShell interactive `emacs.c`/`vi.c` line-editing modes and `curses` hooks; unnecessary when pure POSIX `/bin/sh` (`mrsh`) suffices.
- **`util-linux` (even minimal)**: Acceptable only for gaps `ubase` does not cover.

## Software That Rocks

- **Static Libc & Compilers**: `musl`, `tinycc` (`tinycc-musl`), `qbe`, `cproc`, `lacc`, `scc`.
- **Shells, Build & Base Utils**: `mrsh`, `sbase`, `ubase`, `samurai`, `byacc`, `mandoc`.
- **Init, Network & Daemons**: `finit`, `sinit`, `mdevd`, `sdhcp`, `openresolv`, `quark`, `darkhttpd`, `sfeed`.
- **Minimal Editors & X11/Wayland**: `ed`, `neatvi`, `sam`, `acme`, `dwm`, `st`, `dmenu`.
