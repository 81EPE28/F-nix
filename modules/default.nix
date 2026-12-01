let

  programModules = builtins.mapAttrs (dir: _: ./programs/${dir}) (

    builtins.removeAttrs (builtins.readDir ./programs) [

      "README.md"

      # required modules - included by default

      "modprobe"

      "openresolv"

      "sbase"

      "sh"

      "shadow"

    ]

  );

  serviceModules = builtins.mapAttrs (dir: _: ./services/${dir}) (

    builtins.removeAttrs (builtins.readDir ./services) [

      "README.md"

      # required modules - included by default

      "seatd"

    ]

  );

  providerModules = builtins.map (value: ./providers/${value}) (

    builtins.attrNames (builtins.removeAttrs (builtins.readDir ./providers) [ "README.md" ])

  );

in

{

  default = {

    imports = [

      ./boot

      ./environment

      ./filesystems

      ./finit

      ./hardware

      ./i18n

      ./lib

      ./misc

      ./networking

      ./nixos

      ./nixpkgs

      ./programs/modprobe

      ./programs/openresolv

      ./programs/sbase

      ./programs/sh

      ./programs/shadow

      ./security

      ./services/seatd

      ./system/activation

      ./system/activation/specialisation.nix

      ./system/activation/switchable-system.nix

      ./time

      ./users

    ]

    ++ providerModules;

  };

}

// programModules

// serviceModules

{
  fonts = ./fonts;
  nixos-compat = ./system/nixos-compat.nix;
}
