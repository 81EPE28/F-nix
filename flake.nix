{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  outputs =
    { self }:
    let
      sources = import ./lon.nix;
      lib = import (sources.nixpkgs + "/lib");

      envFPkgs = builtins.getEnv "LON_OVERRIDE_f_pkgs";
      defaultFPkgs = /home/omen/Documents/F-pkgs;
      hasFPkgs =
        if envFPkgs != "" then
          builtins.pathExists (
            if builtins.substring 0 1 envFPkgs == "/" then envFPkgs else "/${envFPkgs}"
          )
        else
          builtins.pathExists defaultFPkgs;
      fPkgsDir =
        if envFPkgs != "" then
          (if builtins.substring 0 1 envFPkgs == "/" then /. + envFPkgs else /. + builtins.getEnv "PWD" + "/${envFPkgs}")
        else
          defaultFPkgs;
      fPkgs = lib.optionalAttrs hasFPkgs (import fPkgsDir { });

      finixPkgsOverlay = final: prev:
        lib.optionalAttrs hasFPkgs {
          inherit (fPkgs) bootMusl;
          inherit (fPkgs) cproc;
          inherit (fPkgs) qbe;
          inherit (fPkgs) samurai;
          inherit (fPkgs) sbase;
          inherit (fPkgs) tccCompiler;
          inherit (fPkgs) tccLibs;
          inherit (fPkgs) ubase;
        };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f (import sources.nixpkgs { inherit system; }));
    in
    {
      nixosModules = import ./modules;
      overlays.decoupling-init = import ./overlays/decoupling-init.nix;
      overlays.finix-pkgs = finixPkgsOverlay;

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
          minimal = import ./pkgs/minimal-bootstrap.nix { inherit pkgs fPkgs; };
          finixExports = lib.optionalAttrs hasFPkgs {
            finix-sbase = fPkgs.sbase;
            finix-ubase = fPkgs.ubase;
            finix-samurai = fPkgs.samurai;
            finix-qbe = fPkgs.qbe;
            finix-cproc = fPkgs.cproc;
          };
        in
        {
          minimal-probe = minimal.staticProbe;
          musl-tcc-probe = minimal.muslTccProbe;
        }
        // finixExports
      );

      devShells = forAllSystems (
        pkgs:
        let
          minimal = import ./pkgs/minimal-bootstrap.nix {
            inherit pkgs;
            fPkgs = lib.optionalAttrs hasFPkgs fPkgs;
          };
        in
        {
          default = import ./shell.nix { inherit pkgs; };
          minimal = minimal.minimalShell;
        }
      );
    };
}
