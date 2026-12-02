# Build the library one module at a time, under either driver.
#
# Evaluation reads `builtins.outputOf`, and the builds need the
# `builder-rpc-v0` system feature. A daemon on Nix 2.36 or later does both
# once it enables `ca-derivations` and `dynamic-derivations`:
#
#   nix build -f examples/fine-grained library-nixpkgs
#   nix build -f examples/fine-grained library-haskell-nix
#
# For any other daemon, `run` carries a Nix that does both and drives a
# store of its own. Set `NIX_DYNAMIC_DRV_STORE` to put that store
# somewhere else.
#
#   nix-build examples/fine-grained -A run
#   ./result/bin/fine-grained-nix build -f examples/fine-grained library-nixpkgs
#   ./result/bin/fine-grained-nix build -f examples/fine-grained library-haskell-nix
{ system ? builtins.currentSystem
, inputs ? import ../../inputs.nix { inherit system; }
}:

let nix-haskell = import ../../default.nix { inherit system inputs; };

    project = nix-haskell (import ./project.nix);

in {

  inherit (project.config.fine-grained) nix run;

  library-nixpkgs = project.nixpkgs.project.packages.fine-grained;

  library-haskell-nix = project.haskell-nix.project.hsPkgs.fine-grained.components.library;

}
