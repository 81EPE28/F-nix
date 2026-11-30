# Provides compatibility options and shims so a Finix system can be built with nixos-rebuild.
{
  config,
  pkgs,
  lib,
  ...
}:
let
  tmpfilesShim = pkgs.writeTextFile {
    name = "systemd-tmpfiles";
    executable = true;
    destination = "/bin/systemd-tmpfiles";
    text = ''
      #!${lib.getExe config.programs.sh.package}
      exec "${config.finit.package}/libexec/finit/tmpfiles" "$@"
    '';
  };
in
{
  options.system.build = lib.mkOption {
    internal = true;
    default = { };

    type = lib.types.submodule {
      freeformType = lib.types.lazyAttrsOf lib.types.anything;

      options = {
        nixos-rebuild = lib.mkOption {
          type = lib.types.package;
          default = pkgs.nixos-rebuild-ng;
          internal = true;
        };

        toplevel = lib.mkOption {
          type = lib.types.anything;
          default = config.system.topLevel;
          internal = true;
        };
      };
    };
  };

  config = {
    environment.systemPackages = [
      # nixos-enter and nixos-install check for systemd-tmpfiles
      (lib.lowPrio tmpfilesShim)
    ];
  };
}
