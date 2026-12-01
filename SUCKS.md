# Software That Sucks (Finix Purge List)

# Inspiration and priority https://github.com/oasislinux/oasis

Prioritize decades of known computer science research and proven, useful software over hype or rewrites.

## Guiding Rules (KISS)

- **Static linking & small libc**: Prefer static binaries (`-static`) with `musl` (`bootMusl`), avoiding `glibc` NSS/locale/dynamic-linker bloat.
- **Minimal C99/POSIX toolchains**: Build standalone C tools in `F-pkgs` via `mkTccPkg` (`tinycc-musl` + `bootMusl`), avoiding `gcc`, `clang`, `llvm`, `rust`, `python3`, `cmake`, `meson`, and `autotools`.
- **Opt-in only (zero default bloat)**: Nothing is pulled unless explicitly requested—drop default `docs/`, `fonts/`, and NixOS compatibility assumptions when unneeded.
- **Polyrepo**: Keep standalone packages and minimal shell/build helpers in `F-pkgs`, and keep `F-nix` focused on system modules, activation, and init decoupling.
- **Decoupling**: Remove coupling to `bash`, `glibc`, `systemd`, `GNU`/`util-linux`, and opinionated NixOS/Nixpkgs assumptions.
- **Never hardcode**: Avoid hardcoding specific shells, paths, toolchains, or system assumptions.

## References (Books, Papers & Wikipedia)

- Coupling (computer programming): https://en.wikipedia.org/wiki/Coupling_(computer_programming)
- Cohesion (computer science): https://en.wikipedia.org/wiki/Cohesion_(computer_science)
- KISS principle: https://en.wikipedia.org/wiki/KISS_principle
- Unix philosophy: https://en.wikipedia.org/wiki/Unix_philosophy
- Dependent type: https://en.wikipedia.org/wiki/Dependent_type
- Region-based memory management: https://en.wikipedia.org/wiki/Region-based_memory_management
- The Unix Programming Environment (Kernighan & Pike): https://en.wikipedia.org/wiki/The_Unix_Programming_Environment
- Types and Programming Languages (Pierce): https://en.wikipedia.org/wiki/Types_and_Programming_Languages
- Suckless rocks / sucks: https://suckless.org/rocks/ and https://suckless.org/sucks/
- Harmful software (`cat-v`): https://harmful.cat-v.org/

## Purge vs. Replacement Table

| Category | Purge (Sucks) | Finix Replacement |
| :--- | :--- | :--- |
| Init / Supervision | `systemd`, `OpenRC`, `SysVinit` | `finit`, `sinit` + POSIX `rc` |
| Libc | `glibc` | `musl` (`bootMusl` built with `tcc`) |
| Compilers & Backend | `gcc`, `clang`, `llvm`, `rust` | `tinycc` (`tcc`), `cproc` + `qbe` |
| Build Systems | `cmake`, `meson`, `autotools`, `waf`, `scons`, `gnumake`, `ninja` | `samurai`, POSIX `make` / `bmake` / `mk` |
| Core Userland | `GNU coreutils`, `util-linux`, `findutils`, `diffutils`, `grep`, `sed`, `gawk` | `sbase` + `ubase` |
| Shells (`/bin/sh`) | non-POSIX shells (`zsh`, `fish`, `csh`), `bash` extensions | `mrsh` / `dash` (no `libedit`/`ncurses`) |
| Parser Generator | `bison` | `byacc` |
| Auth / Privilege | `PAM`, `sudo`, `polkit`, `elogind` | Direct `crypt(3)`, `shadow`, `doas` |
| Device / Hotplug | `udev`, `eudev`, `mdevd` (`skalibs`) | `smdev` + `nldev` |
| Networking / DHCP | `NetworkManager`, `systemd-networkd`, `dhcpcd`, `dhclient` | `sdhcp` + `openresolv` + `ip` |
| Core Libraries | `glib`, `GMP`, `ncurses`, `readline`, `libedit`, `OpenSSL` | Raw C/POSIX, `BearSSL` / `Monocypher` / `LibreSSL` |
| Docs / Metadata | `texinfo` (`info`), GLib `pkg-config` | `mandoc`, `pkgconf` |
| Text Editors | `vim`, `neovim`, `emacs`, `nano` | `ed`, `neatvi`, `sam`, `acme` |
| Desktop / Daemons | `GNOME`, `KDE`, `GTK`, `Qt`, `D-Bus` | `dwm`, `st`, `dmenu`, `slock`, `quark`, `darkhttpd`, `sfeed` |

## Specific Notes

- **`rust`**: For safety, Rust is surpassed by functional languages (Haskell, OCaml, F*, ReasonML, Scala, Elm) and dependent type systems (Idris, Lean4, Coq, Isabelle); for performance, SIMD and tight loops are cleaner in C, and bespoke data structures (arenas, regions, intrusive lists) are awkward under borrow checking.
- **`oksh` / `mksh`**: Carries legacy KornShell interactive line-editing (`emacs.c`/`vi.c`) and `curses` hooks; prefer pure POSIX `mrsh` where interactive editing is unneeded.
- **`agetty` (`util-linux`)**: Bloated TTY/login wrapper; prefer `ubase` `getty`.
- **`grub`**: Heavyweight bootloader with filesystem drivers and scripting; prefer leaner boot / direct kernel boot.
musl instead of glibc
sbase instead of coreutils
ubase instead of util-linux
pigz instead of gzip
mandoc instead of man-db
bearssl instead of openssl
oksh instead of bash
sdhcp instead of dhclient or dhcpcd
vis instead of vim or emacs
byacc instead of bison
perp and sinit instead of sysvinit or systemd
netsurf instead of chromium or firefox
samurai instead of ninja
velox instead of Xorg
netbsd-curses instead of ncurses


https://github.com/oasislinux/oasis
