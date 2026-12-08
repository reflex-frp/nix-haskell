# The subdirectories of `dir`, by name.
#
# Example:
#
#   subdirectories = import ./subdirectories.nix;
#
#   subdirectories ../../modules/patches
#   => { jsaddle-wasm = <path>; splitmix = <path>; }
#
#   subdirectories ./no-subdirectories
#   => { }
dir:

let entries = builtins.readDir dir;

    isDirectory = name: entries.${name} == "directory";

    entryFor = name: {
      inherit name;
      value = dir + "/${name}";
    };

in builtins.listToAttrs (map entryFor (builtins.filter isDirectory (builtins.attrNames entries)))
