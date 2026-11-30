# Finix — Software That Rocks vs. Software That Sucks (Harmful)

References:
- Rocks: https://suckless.org/rocks/
- Sucks: https://suckless.org/sucks/
- Harmful: https://harmful.cat-v.org/

## Software That Sucks (and Is Considered Harmful)

- **Editors**: `vi`, `vim`, `neovim`, `emacs`, `nano` — bloated feature sets, modal/plugin complexity, or heavy runtimes (`emacs` Lisp environment) compared to focused editors (`ed`, `neatvi`, `sam`, `acme`).
- **Shells & Scripting**: `sh`, `zsh`, `csh` — non-POSIX extensions, `[[ ... ]]` shisms, and heavy runtime baggage compared to POSIX `sh` (`dash`, `mrsh`).
- **Toolchain & Core/System Utils**: `gcc`, `glibc`, `llvm`, `rustc`, `python3`, `cmake`, `meson`, `autotools`, GNU `coreutils`, `findutils`, `diffutils`, `sed`, `grep`, `gawk`, `bison` — large closures, `glibc` NSS/locale bloat, and heavy build/runtime chains compared to `musl`, `tinycc` (`tinycc-musl`), `qbe`, `cproc`, `sbase`, `ubase`, `samurai`, and `byacc`.
- **Init, Device, Network & Desktop Bloat**: `systemd`, `sysvinit`, `udev`, `NetworkManager`, `dhclient`, `dhcpcd`, heavy `D-Bus` stacks, `ncurses` (where plain stdio suffices), and bloated desktop/browser stacks — monolithic coupling instead of `finit`, `sinit`, `mdevd`, `sdhcp`, `openresolv`, `dwm`, `st`, `dmenu`, `quark`, and `darkhttpd`.
- **Harmful Software & Architecture Patterns (`cat-v`)**: Excessive locales, XML/YAML configuration bloat, security theater, and non-orthogonal monolithic daemons.

## Software I'm Skeptical About (Use Only If Forced)

- **`oksh` / `mksh`**: Carries legacy KornShell interactive `emacs.c`/`vi.c` line-editing modes and `curses` hooks; unnecessary when pure POSIX `/bin/sh` (`dash` or `mrsh`) suffices.
- **`util-linux` (even minimal)**: Acceptable only for gaps `ubase` does not cover.

## Software That Rocks

- **Static Libc & Compilers**: `musl`, `tinycc` (`tinycc-musl`), `qbe`, `cproc`, `lacc`, `scc`.
- **Shells, Build & Base Utils**: `dash`, `mrsh`, `sbase`, `ubase`, `samurai`, `byacc`, `mandoc`.
- **Init, Network & Daemons**: `finit`, `sinit`, `mdevd`, `sdhcp`, `openresolv`, `quark`, `darkhttpd`, `sfeed`.
- **Minimal Editors & X11/Wayland**: `ed`, `neatvi`, `sam`, `acme`, `dwm`, `st`, `dmenu`.
