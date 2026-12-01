{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  outputs =
    { self }:
    let
      sources = import ./lon.nix;
      lib = import (sources.nixpkgs + "/lib");

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f (import sources.nixpkgs { inherit system; }));
    in
    {
      nixosModules = import ./modules;
      overlays.decoupling-init = import ./overlays/decoupling-init.nix;

      lib.finixSystem =
        {
          lib ? null,
          specialArgs ? { },
          modules ? [ ],
          ...
        }:
        let
          config = lib.evalModules {
            class = "nixos";
            specialArgs = lib.recursiveUpdate { modules = self.nixosModules; } specialArgs;
            modules = [ self.nixosModules.default ] ++ modules;
          };
        in
        config
        // {
          inherit (config._module.args) pkgs;
          inherit lib;
        };

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      packages = forAllSystems (
        pkgs:
        let
          minimal = import ./pkgs/minimal-bootstrap.nix { inherit pkgs; };
        in
        {
          minimal-probe = minimal.staticProbe;
          musl-tcc-probe = minimal.muslTccProbe;
        }
      );

      devShells = forAllSystems (
        pkgs:
        let
          minimal = import ./pkgs/minimal-bootstrap.nix { inherit pkgs; };
        in
        {
          default = import ./shell.nix { inherit pkgs; };
          minimal = minimal.minimalShell;
        }
      );
    };
}
