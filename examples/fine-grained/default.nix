# Build the library one module at a time, under either driver.
#
# Evaluation reads `builtins.outputOf`, and the builds need the
# `builder-rpc-v0` system feature. A daemon on Nix 2.36 or later does both
# once it enables `ca-derivations` and `dynamic-derivations`:
#
#   nix build -f examples/fine-grained library-nixpkgs
#   nix build -f examples/fine-grained library-haskell-nix
{ system ? builtins.currentSystem
, inputs ? import ../../inputs.nix { inherit system; }
}:

let nix-haskell = import ../../default.nix { inherit system inputs; };

    project = nix-haskell (import ./project.nix);

in {

  library-nixpkgs = project.nixpkgs.project.packages.fine-grained;

  library-haskell-nix = project.haskell-nix.project.hsPkgs.fine-grained.components.library;

}
