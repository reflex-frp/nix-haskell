# The attributes of a package's derivation that stdenv's setup reads: the
# stdenv and the dependency lists. A plan carries them, so that sourcing
# the setup gives it the `PATH`, `PKG_CONFIG_PATH` and compiler flags of the
# package's own build.
#
# Example:
#
#   import ./build-environment.nix { inherit lib; } haskellPackages.zlib
#   => { stdenv = <stdenv>;
#        nativeBuildInputs = [ <ghc> <remove-references-to> <pkg-config> ];
#        buildInputs = [ <zlib-dev> ];
#        propagatedBuildInputs = [ <bytestring> ];
#        strictDeps = true;
#      }
{ lib }:

{ drvAttrs, ... }:

let environmentAttributes = [
      "stdenv"
      "strictDeps"
      "depsBuildBuild"
      "depsBuildBuildPropagated"
      "nativeBuildInputs"
      "propagatedNativeBuildInputs"
      "depsBuildTarget"
      "depsBuildTargetPropagated"
      "depsHostHost"
      "depsHostHostPropagated"
      "buildInputs"
      "propagatedBuildInputs"
      "depsTargetTarget"
      "depsTargetTargetPropagated"
    ];

in lib.filterAttrs (name: _: lib.elem name environmentAttributes) drvAttrs
