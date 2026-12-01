{
  config,
  pkgs,
  lib,
  ...
}:
let
  shBin = "${lib.getBin config.programs.sh.package}/bin/sh";
  sbaseBin = "${lib.getBin config.programs.sbase.package}/bin";

  renderInhibitors =
    inhibitors:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (k: v: "${k}=${v}") inhibitors
    )
    + lib.optionalString (inhibitors != { }) "\n";

  empty = pkgs.writeText "no-inhibitors" "";

  checkSwitchInhibitors = pkgs.writeTextFile {
    name = "check-switch-inhibitors";
    executable = true;
    destination = "/bin/check-switch-inhibitors";
    text = ''
      #!${shBin}
      set -eu
      PATH="${sbaseBin}"
      export PATH

      incoming="$1"
      exec >&2

      current_inhibitors="/run/current-system/switch-inhibitors"
      [ -f "$current_inhibitors" ] || current_inhibitors="${empty}"

      new_inhibitors="$incoming/switch-inhibitors"
      [ -f "$new_inhibitors" ] || new_inhibitors="${empty}"

      printf "checking switch inhibitors..."

      diff=""
      while IFS= read -r line; do
        [ -n "$line" ] || continue
        key="''${line%%=*}"
        old_val="''${line#*=}"
        new_line="$(grep -F -m 1 "$key=" "$new_inhibitors" || true)"
        if [ -n "$new_line" ] && [ "''${new_line%%=*}" = "$key" ]; then
          new_val="''${new_line#*=}"
          if [ "$old_val" != "$new_val" ]; then
            diff="''${diff}''${key} : ''${old_val} -> ''${new_val}
      "
          fi
        fi
      done < "$current_inhibitors"

      if [ -n "$diff" ]; then
        printf "\nthere are changes to critical components of the system:\n\n%s\n" "$diff"
        printf "switching into this system is not recommended\n"
        printf "you probably want to run 'switch-to-configuration boot' and reboot instead\n\n"
        printf "if you really want to switch into this configuration directly, set NIXOS_NO_CHECK=1\n"
        exit 1
      else
        printf " done\n"
      fi
    '';
  };
in
{
  options.system.switch.inhibitors = lib.mkOption {
    type = with lib.types; attrsOf str;
    default = { };
    description = ''
      Attribute set of strings that will prevent switching into a configuration when
      they change.
      The switch can be manually forced on the command line if required.
    '';
  };

  config = {
    system.build.inhibitSwitch = pkgs.writeText "switch-inhibitors" (
      renderInhibitors config.system.switch.inhibitors
    );
    system.build.checkSwitchInhibitors = "${checkSwitchInhibitors}/bin/check-switch-inhibitors";
  };
}
