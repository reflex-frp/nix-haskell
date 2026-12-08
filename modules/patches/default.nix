# Every shipped patch, one module per directory beside this file. A patch
# is project config that a project opts into: `patches.<name>.config`,
# applied for each driver and platform where `patches.<name>.enable` is on.
#
# Within a patch's config:
# - a key that names a driver applies to that driver as it is
# - every other key is seeded into the scope that has the patch, so it
#   joins the project's own values
#
# Example:
#
#   patches.splitmix.config = {
#     packages.splitmix.patches = [ ./splitmix-js.patch ];
#     nixpkgs.options.overrides = [ (_: _: { testu01 = null; }) ];
#   };
#   haskell-nix.patches.splitmix.enable = true;
#   => haskell-nix.packages.splitmix.patches = [ ./splitmix-js.patch ],
#      and nothing for the nixpkgs driver
{ config, options, lib, ... }:

with lib;
with (import ../../libs/common { inherit lib; });

let seed = import ../../libs/driver/seed.nix { inherit lib; };

    names = attrNames options.patches;

    enabledIn = scope: name: scope.patches.${name}.enable;

    commonPart = name: removeAttrs config.patches.${name}.config driver-names;

    driverPart = driver: name: config.patches.${name}.config.${driver} or {};

    # The common part, seeded option by option into the options `declared`.
    seeded = declared: name:
      let optionFor = key:
            declared.${key} or (throw "patch `${name}` sets `${key}`, which this scope has no option for");
      in mapAttrs (key: seed.value (optionFor key)) (commonPart name);

    # A platform adds nothing for a patch its whole driver has, which
    # haskell.nix would otherwise apply twice.
    platform-config = { driver, entry, entry-options }:
      mkMerge (map
        (name: mkIf (enabledIn entry name && !(enabledIn config.${driver} name))
          (seeded entry-options name))
        names);

    anyPlatform = driver: name:
      any (entry: enabledIn entry name) (attrValues config.${driver}.platforms);

    driverConfig = driver: {
      ${driver} = mkMerge (concatMap
        (name: [
          (mkIf (enabledIn config.${driver} name) (seeded options.${driver} name))
          (mkIf (enabledIn config.${driver} name || anyPlatform driver name) (driverPart driver name))
        ])
        names);
    };

in {

  imports = attrValues (subdirectories ./.) ++ [
    (scoped-options {
      namespace = "patches";
      inherit platform-config;
    })
  ];

  config = mkMerge (map driverConfig driver-names);

}
