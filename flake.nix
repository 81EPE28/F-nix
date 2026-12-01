{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  outputs =
    { self }:
    let
      sources = import ./lon.nix;
      lib = import (sources.nixpkgs + "/lib");

      envFPkgs = builtins.getEnv "LON_OVERRIDE_f_pkgs";
      fPkgsSrc =
        if envFPkgs != "" then
          (if builtins.substring 0 1 envFPkgs == "/" then /. + envFPkgs else /. + builtins.getEnv "PWD" + "/${envFPkgs}")
        else if sources ? f_pkgs then
          sources.f_pkgs
        else
          builtins.fetchGit {
            url = "https://github.com/F-pkgs.git";
            ref = "main";
            rev = "d5e90f90275fe629ab29e26616aa86ea563143c2";
          };
      hasFPkgs = true;
      fPkgs = import fPkgsSrc { };

      finixPkgsOverlay = final: prev:
        lib.optionalAttrs hasFPkgs {
          inherit (fPkgs) bootMusl;
          inherit (fPkgs) cproc;
          inherit (fPkgs) dash;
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
          default = import ./shell.nix { inherit pkgs fPkgs; };
          minimal = minimal.minimalShell;
        }
      );
    };
}
