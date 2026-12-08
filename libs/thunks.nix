# Resolve every subdirectory of `dir` through ./thunk.nix. The result maps
# dependency name to source. Equivalent to nix-thunk's
# `mapSubdirectories thunkSource`.
#
# Example:
#
#   import ./thunks.nix ../pins
#   => { haskell-nix = <source>; nixpkgs = <source>; }
dir:

let thunkSource = import ./thunk.nix;

    subdirectories = import ./prelude/subdirectories.nix;

in builtins.mapAttrs (_: thunkSource) (subdirectories dir)
