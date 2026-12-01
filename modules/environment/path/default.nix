{  config,
  pkgs,
  lib,
  ...
}:
{
  options = {
    environment.systemPackages = lib.mkOption {
      type = with lib.types; listOf package;
      default = [ ];
    };

    environment.pathsToLink = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [ "/" ];
      description = "List of directories to be symlinked in {file}`/run/current-system/sw`.";
    };

    environment.extraSetup = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Shell fragments to be run after the system environment has been created. This should only be used for things that need to modify the internals of the environment, e.g. generating MIME caches. The environment being built can be accessed at $out.";
    };

    environment.path = lib.mkOption {
      type = lib.types.path;
      readOnly = true;
    };
  };

  config = {
    environment.pathsToLink = [
      "/bin"
      "/lib"
      "/sbin"
    ];

    environment.path = pkgs.buildEnv {
      name = "system-path";
      paths = config.environment.systemPackages;
      pathsToLink = config.environment.pathsToLink;

      ignoreCollisions = true;

      postBuild = ''
        find "$out/bin" -maxdepth 1 -name ".*-wrapped" -type l -delete 2>/dev/null || true
        ${config.environment.extraSetup}
      '';
    };
  };
}
