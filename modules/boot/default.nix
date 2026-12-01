{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./bootspec.nix
    ./efi.nix
    ./initrd.nix
    ./kernel.nix
    ./sysctl.nix
  ];

  options.boot.init = lib.mkOption {
    type = lib.types.path;
    default = "${config.finit.package}/bin/finit";
    defaultText = lib.literalExpression ''"''${config.finit.package}/bin/finit"'';
    description = ''
      Executable run as stage-2 PID 1, symlinked as `''${config.system.build.toplevel}/init`.
    '';
  };

  config = {
    finit.tasks.remount-nix-store = {
      description = "remount the nix store in read only mode";
      runlevel = "S";
      command = pkgs.writeTextFile {
        name = "remount-nix-store.sh";
        executable = true;
        text = ''
          #!${lib.getExe config.programs.sh.package}
          export PATH="${lib.makeBinPath ([ config.programs.sbase.package ] ++ lib.optional (pkgs ? ubase) pkgs.ubase)}:/bin:/sbin"

          # Make /nix/store a read-only bind mount to enforce immutability of
          # the Nix store. Note that we can't use "chown root:nixbld" here
          # because users/groups might not exist yet.
          chown 0:30000 /nix/store 2>/dev/null || true
          chmod 1775 /nix/store 2>/dev/null || true

          is_ro=0
          while read -r _ mp _ opts _ _; do
            if [ "$mp" = "/nix/store" ]; then
              case ",$opts," in
                *,ro,*) is_ro=1 ;;
                *) is_ro=0 ;;
              esac
            fi
          done < /proc/mounts

          if [ "$is_ro" -eq 0 ]; then
            mount --bind /nix/store /nix/store
            mount -o remount,ro,bind /nix/store
          fi
        '';
      };
    };

    # task to run if ctrl-alt-del is pressed - this condition is asserted by finit upon receiving SIGINT (from the kernel).
    finit.tasks.ctrl-alt-del = {
      description = "rebooting system";
      runlevel = "12345789";
      conditions = "sys/key/ctrlaltdel";
      command = "${config.finit.package}/bin/initctl reboot";
    };
  };
}
