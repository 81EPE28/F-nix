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
