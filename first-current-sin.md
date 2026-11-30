# First Current Sin in the Finix Bootstrap Chain

Reality-check causality trace for the `musl-tcc` + `minimal-bootstrap.musl` probe (`284` transitive `.drv`s).

## Numbered Causality Chain (1 to N)

1. finix-musl-tcc-probe
2. musl-1.2.6.drv[0m
3. bash-5.3.drv[0m

## Diagnosis

- **First offending derivation in this probe chain:** `bash-5.3` (`xgcc-16.2.0` and `glibc` are eliminated).
- **Why it enters:** `pkgs.minimal-bootstrap.musl` still pulls `bash-5.3.drv` in its derivation graph.

## Elimination Targets (Order of Removal)

1. **Eliminate `bash-5.3` from `minimal-bootstrap.musl`** (or replace with `dash` / `oksh` / `mrsh` / `kaem` or a pinned static FOD build).
2. **Keep `musl-tcc` (`244` `.drv`s)** as the minimal pre-GCC C compiler base.
3. **Verify zero `gcc`, `xgcc`, `glibc`, `bash`, `python3`, and `rustc` paths** remain via `nix-store -qR <drvPath> | grep -E 'gcc|xgcc|glibc|bash|python|rust'`.
