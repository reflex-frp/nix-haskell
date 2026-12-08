# The packages built content-addressed: the scope of the top-level
# `content-addressed`, where what a package states for itself decides
# over it.
#
# Example:
#
#   import ./packages.nix { inherit lib; } {
#     scope = "local";
#     local = [ "frontend" "common" ];
#     all = <not read>;
#     packages = {
#       common = { contentAddressed = false; fine-grained.enable = null; };
#       aeson = { contentAddressed = null; fine-grained.enable = true; };
#     };
#   }
#   => [ "frontend" "aeson" ]
{ lib }:

{ scope, local, all, packages }:

with (import ../common { inherit lib; });

scoped-packages {
  inherit scope local all packages;
  stated = import ./stated.nix;
}
