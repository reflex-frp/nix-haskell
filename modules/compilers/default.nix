# Every shipped compiler, one module per directory beside this file. Each
# declares `compilers.<name>`: its settings, the `platform` it compiles
# for, and `entry`, its `compiler.platforms` entry for a set of settings.
# This module adds the driver and platform scopes of the settings, and
# seeds each enabled compiler's entry into that driver's compiler.
#
# Example:
#
#   compilers.ghc-wasm-meta = {
#     enable = true;
#     flavour = "9.12";
#   };
#   nixpkgs.compilers.ghc-wasm-meta.enable = false;
#   => haskell-nix.compiler.platforms.wasi32 = <the 9.12 bindist entry>,
#      and nothing for the nixpkgs driver
{ config, options, lib, ... }:

with lib;
with (import ../../libs/common { inherit lib; });

let seed = import ../../libs/driver/seed.nix { inherit lib; };

    names = attrNames options.compilers;

    enabledIn = scope: name: scope.compilers.${name}.enable;

    entryFor = scope: name: config.compilers.${name}.entry scope.compilers.${name};

    driverEntries = driver: name:
      optionalAttrs (enabledIn config.${driver} name) {
        ${config.compilers.${name}.platform} = entryFor config.${driver} name;
      };

    platformEntries = driver: name:
      mapAttrs (_: entry: entryFor entry name)
        (filterAttrs (_: entry: enabledIn entry name) config.${driver}.platforms);

    # A platform scope decides over a driver-wide one for its own platform.
    entriesOf = driver: name: driverEntries driver name // platformEntries driver name;

    onePerPlatform = platform: entries:
      if length entries == 1
      then head entries
      else throw "more than one shipped compiler is enabled for ${platform}";

    driverConfig = driver: {
      ${driver}.compiler = seed.value options.${driver}.compiler {
        platforms = zipAttrsWith onePerPlatform (map (entriesOf driver) names);
      };
    };

in {

  imports = attrValues (subdirectories ./.) ++ [
    (scoped-options { namespace = "compilers"; })
  ];

  config = mkMerge (map driverConfig driver-names);

}
