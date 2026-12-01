<<<<<<< HEAD
#!@bash@/bin/bash
set -euo pipefail
=======
#!@shell@
set -eu
>>>>>>> c5ac3e0 (finit/activation: use POSIX sh and default to dash)

out="@out@"
localeArchive="@localeArchive@"
distroId="@distroId@"
installHook="@installHook@"
inhibitCheck="@inhibitCheck@"
finit="@finit@"
logger="@logger@"
coreutils="@coreutils@"

action="${1-}"

case "$action" in
  switch|boot|test)
    ;;
  *)
    cat >&2 <<EOF
Usage: $0 [switch|boot|test]

switch:       make the configuration the boot default and activate now
boot:         make the configuration the boot default
test:         activate the configuration, but don't make it the boot default
EOF
    exit 1
    ;;
esac

# Verify this is a NixOS / Finix installation
os_id=""
if [ -r /etc/os-release ]; then
  while IFS= read -r line; do
    case "$line" in
      ID=*)
        os_id="${line#ID=}"
        os_id="${os_id#\"}"
        os_id="${os_id%\"}"
        ;;
    esac
  done < /etc/os-release
fi
if [ ! -f /etc/NIXOS ] && [ "$os_id" != "$distroId" ]; then
  echo "This is not a Finix/NixOS installation!" >&2
  exit 1
fi

"$logger/bin/logger" -t finix "starting switch-to-configuration ($action)"

if [ "$action" != "boot" ] && [ "${NIXOS_NO_CHECK-}" != "1" ]; then
  if ! "$inhibitCheck" "$out"; then
    exit 1
  fi
fi

# install bootloader
if [ "$action" = "switch" ] || [ "$action" = "boot" ]; then
  if ! "$installHook" "$out"; then
    exit 1
  fi
fi

# sync filesystem
if [ "${NIXOS_NO_SYNC-}" != "1" ]; then
  sync || true
fi

if [ "$action" = "boot" ]; then
  exit 0
fi

"$logger/bin/logger" -t finix "switching to system configuration $out"
echo "activating the configuration..." >&2

res=0
if ! "$out/activate"; then
  res=2
fi

# Ask finit (or equivalent) to reload its units
if ! "$finit/bin/initctl" reload; then
  if [ "$res" -eq 0 ]; then
    res=3
  fi
fi

if [ "$res" -eq 0 ]; then
  "$logger/bin/logger" -t finix "finished switching to system configuration $out"
else
  "$logger/bin/logger" -t finix -p user.err "switching to system configuration $out failed (status $res)"
fi

exit "$res"
