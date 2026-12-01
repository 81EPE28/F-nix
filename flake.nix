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

      mkFPkgs =
        system:
        import sources.f_pkgs {
          inherit system;
        };

      finixPkgsOverlay = final: _:
        let
          fp = mkFPkgs final.stdenv.hostPlatform.system;
        in
        {
          inherit (fp)
            bootMusl
            cproc
            dash
            qbe
            samurai
            sbase
            tccCompiler
            tccLibs
            ubase
            ;
        };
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

      packages = lib.genAttrs systems (
        system:
        let
          fp = mkFPkgs system;
          minimal = import ./pkgs/minimal-bootstrap.nix {
            inherit system;
            fPkgs = fp;
          };
        in
        {
          minimal-probe = minimal.staticProbe;
          musl-tcc-probe = minimal.muslTccProbe;
          finix-sbase = fp.sbase;
          finix-ubase = fp.ubase;
          finix-samurai = fp.samurai;
          finix-qbe = fp.qbe;
          finix-cproc = fp.cproc;
        }
      );

      devShells = lib.genAttrs systems (
        system:
        let
          fp = mkFPkgs system;
          minimal = import ./pkgs/minimal-bootstrap.nix {
            inherit system;
            fPkgs = fp;
          };
        in
        {
          default = import ./shell.nix {
            inherit system;
            fPkgs = fp;
          };
          minimal = minimal.minimalShell;
        }
      );
    };
}
