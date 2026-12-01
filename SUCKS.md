# Software That Sucks (Finix Purge List)

| Category | Purge (Sucks) | Finix Replacement |
| :--- | :--- | :--- |
| Init / Supervision | `systemd`, `OpenRC`, `SysVinit` | `finit` + POSIX `rc` |
| Libc | `glibc` | `musl` (built with `tcc`) |
| Compilers | `gcc`, `clang` | `tinycc` (`tcc`), `cproc` + `qbe` |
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
