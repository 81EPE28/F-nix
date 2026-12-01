{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.sdhcp;
in
{
  options.programs.sdhcp = {
    enable = lib.mkEnableOption "sdhcp, a simple DHCP client";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.sdhcp;
      defaultText = lib.literalExpression "pkgs.sdhcp";
      description = "The sdhcp package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
  };
}
