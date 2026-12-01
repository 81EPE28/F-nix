# Software That Sucks (Finix Purge List)

Prioritize decades of known computer science research and proven, useful software over hype or rewrites.

## References (Books & Wikipedia)

- Coupling (computer programming): https://en.wikipedia.org/wiki/Coupling_(computer_programming)
- Cohesion (computer science): https://en.wikipedia.org/wiki/Cohesion_(computer_science)
- Dependent type: https://en.wikipedia.org/wiki/Dependent_type
- Region-based memory management: https://en.wikipedia.org/wiki/Region-based_memory_management
- The Unix Programming Environment (Kernighan & Pike): https://en.wikipedia.org/wiki/The_Unix_Programming_Environment
- Types and Programming Languages (Pierce): https://en.wikipedia.org/wiki/Types_and_Programming_Languages

| Category | Purge (Sucks) | Finix Replacement |
| :--- | :--- | :--- |
| Init / Supervision | `systemd`, `OpenRC`, `SysVinit` | `finit` + POSIX `rc` |
| Libc | `glibc` | `musl` (built with `tcc`) |
| Compilers | `gcc`, `clang`, `rust` | `tinycc` (`tcc`), `cproc` + `qbe` |
| Build Systems | `cmake`, `meson`, `autotools`, `waf`, `scons`, `gnumake`, `ninja` | `samurai`, POSIX `make` / `bmake` / `mk` |
| Core Userland | `GNU coreutils`, `util-linux`, `findutils`, `diffutils`, `grep`, `sed`, `gawk` | `sbase` + `ubase` |
| Shells | non-POSIX shells (`zsh`, `fish`) | `dash` / `oksh` / `mrsh` (no `libedit`/`ncurses`) |
| Auth / Privilege | `PAM`, `sudo`, `polkit`, `elogind` | Direct `crypt(3)`, `shadow`, `doas` |
| Device / Hotplug | `udev`, `eudev`, `mdevd` (`skalibs`) | `smdev` + `nldev` |
| Networking / DHCP | `NetworkManager`, `systemd-networkd`, `dhcpcd`, `dhclient` | `sdhcp` + `ip` / `wpa_supplicant` |
| Core Libraries | `glib`, `GMP`, `ncurses`, `readline`, `libedit`, `OpenSSL` | Raw C/POSIX, `BearSSL` / `LibreSSL` |
| Docs / Metadata | `texinfo` (`info`), GLib `pkg-config` | `mandoc`, `pkgconf` |
| Desktop / GUI | `GNOME`, `KDE`, `GTK`, `Qt`, `D-Bus` | `dwm`, `st`, `dmenu`, `slock`, `surf` |

- **agetty** (`util-linux`): Bloated TTY line-discipline/login wrapper; prefer `ubase` `getty` or minimal TTY handling.
- **grub**: Heavyweight bootloader with filesystem drivers, scripting, and configuration bloat; prefer leaner boot / direct kernel boot.

- **rust**: If you want to argue about safety, Rust is crushed by functional languages (Haskell, OCaml, F*, ReasonML, Scala, Elm) and especially dependent type systems (Idris, Lean4, Coq, Isabelle); if you want to argue performance, SIMD and tight loops are better in C, and bespoke data structures cannot be modeled cleanly with regions or low-level linked lists or arenas.
