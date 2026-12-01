{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.i18n = {
    localeArchive = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Optional path to a prebuilt locale archive directory.
      '';
    };

    defaultLocale = lib.mkOption {
      type = lib.types.str;
      default = "en_US.UTF-8";
      example = "nl_NL.UTF-8";
      description = ''
        The default locale.  It determines the language for program
        messages, the format for dates and times, sort order, and so on.
        It also determines the character set, such as UTF-8.
      '';
    };

    extraLocaleSettings = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        LC_MESSAGES = "en_US.UTF-8";
        LC_TIME = "de_DE.UTF-8";
      };
      description = ''
        A set of additional system-wide locale settings other than
        `LANG` which can be configured with
        {option}`i18n.defaultLocale`.
      '';
    };

    supportedLocales = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = lib.unique (
        builtins.map
          (l: (lib.replaceStrings [ "utf8" "utf-8" "UTF8" ] [ "UTF-8" "UTF-8" "UTF-8" ] l) + "/UTF-8")
          (
            [
              "C.UTF-8"
              "en_US.UTF-8"
              config.i18n.defaultLocale
            ]
            ++ (lib.attrValues (lib.filterAttrs (n: _v: n != "LANGUAGE") config.i18n.extraLocaleSettings))
          )
      );
      defaultText = lib.literalExpression ''
        lib.unique
          (builtins.map (l: (lib.replaceStrings [ "utf8" "utf-8" "UTF8" ] [ "UTF-8" "UTF-8" "UTF-8" ] l) + "/UTF-8") (
            [
              "C.UTF-8"
              "en_US.UTF-8"
              config.i18n.defaultLocale
            ] ++ (lib.attrValues (lib.filterAttrs (n: v: n != "LANGUAGE") config.i18n.extraLocaleSettings))
          ))
      '';
      example = [
        "en_US.UTF-8/UTF-8"
        "nl_NL.UTF-8/UTF-8"
        "nl_NL/ISO-8859-1"
      ];
      description = ''
        List of locales that the system should support.  The value
        `"all"` means all configured locales will be included.
      '';
    };
  };

  config = {
    environment.systemPackages =
      lib.optional (config.i18n.localeArchive != null && config.i18n.supportedLocales != [ ]) (
        lib.setPrio (-1) config.i18n.localeArchive
      );

    finit.environment = lib.mkIf (config.i18n.supportedLocales != [ ]) (
      {
        LANG = config.i18n.defaultLocale;
      }
      // lib.optionalAttrs (config.i18n.localeArchive != null) {
        LOCALE_ARCHIVE = "${config.i18n.localeArchive}/lib/locale/locale-archive";
      }
      // config.i18n.extraLocaleSettings
    );

    # System-wide locale settings for finit and user sessions.
    environment.etc."locale.conf".text = ''
      LANG=${config.i18n.defaultLocale}
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (n: v: "${n}=${v}") config.i18n.extraLocaleSettings
      )}
    '';

  };
}
