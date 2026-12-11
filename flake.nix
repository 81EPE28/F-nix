{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  outputs =
    { self }:
    let
      tamalFor = sys: import ./nix/tamal { system = sys; };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forSystems =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) systems
        );

      mkFPkgs =
        system:
        import (tamalFor system).f_pkgs {
          inherit system;
        };

      finixPkgsOverlay = final: _:
        let
          fp = import (tamalFor final.stdenv.hostPlatform.system).f_pkgs {
            system = final.stdenv.hostPlatform.system;
          };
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
          resolvedLib = if lib != null then lib else import ((tamalFor "x86_64-linux").nixpkgs + "/lib");
          config = resolvedLib.evalModules {
            class = "nixos";
            specialArgs = resolvedLib.recursiveUpdate { modules = self.nixosModules; } specialArgs;
            modules = [ self.nixosModules.default ] ++ modules;
          };
        in
        config
        // {
          inherit (config._module.args) pkgs;
          lib = resolvedLib;
        };

      packages = forSystems (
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

      devShells = forSystems (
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
