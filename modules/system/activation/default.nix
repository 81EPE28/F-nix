{
  config,
  pkgs,
  lib,
  ...
}:
let
  scriptOpts = {
    options = {
      deps = lib.mkOption {
        type = with lib.types; listOf str;
        default = [ ];
        description = "List of dependencies. The script will run after these.";
      };
      text = lib.mkOption {
        type = lib.types.lines;
        description = "The content of the script.";
      };
    };
  };
  checkAssertWarn = lib.asserts.checkAssertWarn config.assertions config.warnings;
in
{
  options.system.build = lib.mkOption {
    internal = true;
    default = { };
    type = lib.types.submodule {
      freeformType = lib.types.lazyAttrsOf lib.types.anything;
    };
    description = ''
      Internal build artifacts and helpers attached to the system configuration.
    '';
  };

  options.system.topLevel = lib.mkOption {
    type = lib.types.path;
    description = "top-level system derivation";
    readOnly = true;
  };

  options.system.activation = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to enable system activation scripts.
      '';
    };

    scripts = lib.mkOption {
      type = with lib.types; attrsOf (coercedTo str lib.noDepEntry (submodule scriptOpts));
      default = { };

      example = lib.literalExpression ''
        { stdio.text =
          '''
            # Needed by some programs.
            ln -sfn /proc/self/fd /dev/fd
            ln -sfn /proc/self/fd/0 /dev/stdin
            ln -sfn /proc/self/fd/1 /dev/stdout
            ln -sfn /proc/self/fd/2 /dev/stderr
          ''';
        }
      '';

      description = ''
        A set of shell script fragments that are executed when a NixOS
        system configuration is activated.  Examples are updating
        /etc, creating accounts, and so on.  Since these are executed
        every time you boot the system or run
        {command}`nixos-rebuild`, it's important that they are
        idempotent and fast.
      '';
    };

    path = lib.mkOption {
      type = with lib.types; listOf package;
      default = [ ];
      description = ''
        Packages added to the `PATH` environment variable of activation scripts.
      '';
    };

    shell = lib.mkOption {
      type = lib.types.str;
      default = lib.mkDefault "${config.programs.sh.package}/bin/sh";
      defaultText = lib.literalExpression "${config.programs.sh.package}/bin/sh";
      description = "Shell interpreter path used by the generated activation script.";
    };

    out = lib.mkOption {
      type = lib.types.path;
      description = "the actual script to run on activation....";
      readOnly = true;
    };
  };

  config = {
    system.activation.out =
      let
        set' = lib.mapAttrs (
          a: v:
          v
          // {
            text = ''
              #### Activation script snippet ${a}:
              _localstatus=0
              ${v.text} || _localstatus=$?

              if [ "$_localstatus" -gt 0 ]; then
                _status=1
                printf "Activation script snippet '%s' failed (%s)\n" "${a}" "$_localstatus"
              fi
            '';
          }
        ) config.system.activation.scripts;
      in
      pkgs.writeTextFile {
        name = "activate";
        executable = true;
        text = ''
        #!${config.system.activation.shell}

        systemConfig='@systemConfig@'

        export PATH=/empty
        for i in ${toString config.system.activation.path}; do
            PATH=$PATH:$i/bin:$i/sbin
        done

        _status=0
        # Ensure a consistent umask.
        umask 0022

        ${lib.textClosureMap lib.id set' (lib.attrNames set')}

        # Make this configuration the current configuration.
        # The readlink is there to ensure that when $systemConfig = /system
        # (which is a symlink to the store), /run/current-system is still
        # used as a garbage collection root.
        ln -sfn "$(readlink -f "$systemConfig")" /run/current-system

        exit $_status
      '';
      };

    system.activation.scripts.specialfs = ''
      mkdir -p /run /tmp /var
      ln -sfn /run /var/run
    '';

    finit.tmpfiles.rules = [
      "d /etc"
      "d /run"
      "d /tmp"
      "d /var"
      "d /var/cache"
      "d /var/db"
      "d /var/empty"
      "d /var/lib"
      "d /var/log"
      "d /var/spool"
      "L+ /var/run - - - - /run"
    ];

    system.activation.path = map lib.getBin (
      [
        config.programs.sbase.package
        config.programs.sh.package
      ]
      ++ lib.optional (pkgs ? ubase) pkgs.ubase
      ++ lib.optional (pkgs ? shadow) pkgs.shadow
    );

    system.topLevel = (checkAssertWarn (
      pkgs.runCommand "finix-system" {
        preferLocalBuild = true;
        allowSubstitutes = false;
      } (''
            mkdir -p $out $out/bin

            echo -n "finix" > $out/nixos-version

            cp ${config.system.activation.out} $out/activate

            ${lib.getBin config.programs.sbase.package}/bin/sed -i "s|@systemConfig@|$out|g" $out/activate

            ln -sr ${config.boot.init} $out/init
            ln -s ${config.environment.path} $out/sw
            ln -s ${config.system.build.inhibitSwitch} $out/switch-inhibitors

            mkdir $out/specialisation

            ${lib.concatMapAttrsStringSep "\n" (
              k: v: "ln -s ${v.system.topLevel} $out/specialisation/${lib.escapeShellArg k}"
            ) config.specialisation}
          ''
          + lib.optionalString config.boot.kernel.enable ''
            ln -s ${config.boot.kernelPackages.kernel}/${
              config.boot.kernelPackages.kernel.target or "bzImage"
            } $out/kernel
            ln -s ${config.system.modulesTree} $out/kernel-modules
            ln -s ${config.hardware.firmware}/lib/firmware $out/firmware
          ''
          + lib.optionalString config.boot.initrd.enable ''
            ln -s ${config.boot.initrd.package}/initrd $out/initrd
          ''
          + ''
            cp ${../../finit/switch-to-configuration.sh} $out/bin/switch-to-configuration
            ${lib.getBin config.programs.sbase.package}/bin/sed -i \
              -e "s|@out@|$out|g" \
              -e "s|@shell@|${lib.getExe config.programs.sh.package}|g" \
              -e "s|@sh@|${lib.getExe config.programs.sh.package}|g" \
              -e "s|@distroId@|finix|g" \
              -e "s|@finit@|${config.finit.package}|g" \
              -e "s|@logger@|${config.programs.sh.package}|g" \
              -e "s|@installHook@|${config.providers.bootloader.installHook}|g" \
              -e "s|@inhibitCheck@|${config.system.build.checkSwitchInhibitors}|g" \
              $out/bin/switch-to-configuration
          ''
          + lib.optionalString config.boot.bootspec.enable ''
            ${config.boot.bootspec.writer}
          ''
          + lib.optionalString (config.boot.bootspec.enable && config.boot.bootspec.enableValidation) ''
            ${config.boot.bootspec.validator} "$out/${config.boot.bootspec.filename}"
          ''
      )
    ));
  };
}
