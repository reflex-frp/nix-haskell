# A module that declares every settable option of one namespace of shipped
# modules again in the lower scopes:
# - `<driver>.<namespace>`, defaulting to the top-level value
# - `platforms.<platform>.<namespace>`, defaulting as declared
# - `<driver>.platforms.<platform>.<namespace>`, defaulting to the
#   `platforms.<platform>` value when the project has that platform
#
# `platform-config` is config for each `<driver>.platforms.<platform>`
# entry, called with the driver, the entry's values and its options.
#
# Example:
#
#   imports = [ (scoped-options { namespace = "patches"; }) ];
#   # beside a module declaring patches.splitmix.enable, default false
#   => haskell-nix.patches.splitmix.enable, default
#        config.patches.splitmix.enable
#      platforms.<name>.patches.splitmix.enable, default false
#      haskell-nix.platforms.<name>.patches.splitmix.enable, default
#        config.platforms.<name>.patches.splitmix.enable
#      and the same for nixpkgs
{ lib }:

{ namespace, platform-config ? _: {} }:

{ config, options, ... }:

with lib;

let top = config;

    driver-names = import ../driver/names.nix;

    is-settable = import ../prelude/is-settable.nix { inherit lib; };

    entries = mapAttrs (_: filterAttrs (_: is-settable)) options.${namespace};

    copy = names: intersectAttrs (genAttrs names (_: null));

    asDeclared = mapAttrs
      (_: mapAttrs (_: option: mkOption (copy [ "type" "description" "example" "default" ] option)))
      entries;

    # Hidden from the manual, like the mirrored options.
    inheritedFrom = upper: mapAttrs
      (name: mapAttrs (field: option: mkOption (copy [ "type" "description" "example" ] option // {
        default = upper.${name}.${field};
        visible = false;
      })))
      entries;

    platformsOption = module: mkOption {
      type = types.attrsOf (types.submodule module);
    };

    topPlatformModule = {
      options.${namespace} = asDeclared;
    };

    driverPlatformModule = driver: { name, config, options, ... }: {
      options.${namespace} =
        if top.platforms ? ${name}
        then inheritedFrom top.platforms.${name}.${namespace}
        else asDeclared;

      config = platform-config {
        inherit driver;
        entry = config;
        entry-options = options;
      };
    };

    driverOptions = driver: {
      ${namespace} = inheritedFrom top.${namespace};
      platforms = platformsOption (driverPlatformModule driver);
    };

in {

  options = {
    platforms = platformsOption topPlatformModule;
  } // genAttrs driver-names driverOptions;

}
