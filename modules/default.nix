let
  programModules = builtins.mapAttrs (dir: _: ./programs/${dir}) (
    builtins.removeAttrs (builtins.readDir ./programs) [ "README.md" ]
  );
  serviceModules = builtins.mapAttrs (dir: _: ./services/${dir}) (
    builtins.removeAttrs (builtins.readDir ./services) [ "README.md" ]
  );
  providerModules = builtins.mapAttrs (dir: _: ./providers/${dir}) (
    builtins.removeAttrs (builtins.readDir ./providers) [ "README.md" ]
  );
in
{
  default = {
    imports = [ ];
  };
}
// programModules
// serviceModules
// providerModules
// {
  boot = ./boot;
  environment = ./environment;
  filesystems = ./filesystems;
  finit = ./finit;
  fonts = ./fonts;
  hardware = ./hardware;
  i18n = ./i18n;
  lib = ./lib;
  misc = ./misc;
  networking = ./networking;
  nixos = ./nixos;
  nixpkgs = ./nixpkgs;
  security = ./security;
  system-activation = ./system/activation;
  nixos-compat = ./system/nixos-compat.nix;
  time = ./time;
  users = ./users;
}
