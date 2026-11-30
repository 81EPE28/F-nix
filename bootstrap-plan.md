# Finix Minimal Bootstrap Plan

1. **Keep `F-nix` minimal**: Hold only the core OS modules (`finit`, `sbase`, `sdhcp`, `sh`, `mdevd`, `getty`, `nix-daemon`), `without-systemd`, and minimal bootstrap/setup helpers in `F-nix` with minimal code.
2. **Adopt a packages polyrepo (`F-pkgs`)**: Move/add standalone package definitions (`sbase`, `ubase`, `qbe`, `cproc`, `samurai`, `oksh`/`dash`, `sdhcp`, and minimal suckless/desktop tools) into a dedicated package repository consumed as a pinned input.
3. **Use `lon` now, migrate to `nixtamal` later**: Keep `lon.nix`/`lon.lock` working during bootstrap and static `musl` validation, then swap the input/builder layer to `nixtamal` while keeping OS modules decoupled.
4. **Decouple scripts & verify closures**: Audit shell scripts (`setup-etc.sh`, `switch-to-configuration.sh`, `pkgs/finix-setup`) for POSIX `sh` compatibility and verify static linking (`readelf -d`) and minimal `.drv` closures (`nix-store -qR`, `nix why-depends --derivation`).
