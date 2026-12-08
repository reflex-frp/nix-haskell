# A package derivation built content-addressed. Apply it after any
# `overrideCabal`, which rebuilds the derivation and drops this change.
#
# Example:
#
#   content-addressed = import ./content-addressed.nix;
#
#   (content-addressed hp.hello).__contentAddressed
#   => true
drv:

drv.overrideAttrs (_: {
  __contentAddressed = true;
  outputHashMode = "recursive";
  outputHashAlgo = "sha256";
})
