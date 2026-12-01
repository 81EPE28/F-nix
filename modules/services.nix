{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.finix.services;
in
{
  options.finix.services = {
    nixDaemon = {
      enable = lib.mkEnableOption "nix-daemon defaults";

      settings = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          trusted-users = [
            "root"
            "@wheel"
          ];
        };
        description = "Default Nix daemon settings when enabled.";
      };
    };

    sysklogd.enable = lib.mkEnableOption "sysklogd service";

    getty.enable = lib.mkEnableOption "getty service";

    netTools.enable = lib.mkEnableOption "iw and dropbear system packages";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.nixDaemon.enable {
      services.nix-daemon = {
        enable = true;
        inherit (cfg.nixDaemon) settings;
      };
    })

    (lib.mkIf cfg.sysklogd.enable {
      services.sysklogd.enable = true;
    })

    (lib.mkIf cfg.getty.enable {
      services.getty.enable = true;
    })

    (lib.mkIf cfg.netTools.enable {
      environment.systemPackages = with pkgs; [
        iw
        dropbear
      ];
    })
  ];
}
