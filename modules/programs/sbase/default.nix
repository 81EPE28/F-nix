{ config, lib, pkgs, ... }:

let
  cfg = config.programs.sbase;
in
{
  options.programs.sbase = {
    enable = lib.mkEnableOption "sbase POSIX utilities";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.sbase;
      defaultText = lib.literalExpression "pkgs.sbase";
      description = "Package providing sbase utilities.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ (lib.mkDefault cfg.package) ];
  };
}
