# The packages built module by module: the scope of the top-level
# `fine-grained.enable`, where a package's own `fine-grained.enable`
# decides over it.
#
# Example:
#
#   import ./packages.nix { inherit lib; } {
#     scope = "local";
#     local = [ "frontend" "common" ];
#     all = <not read>;
#     packages = {
#       common.fine-grained.enable = false;
#       aeson.fine-grained.enable = true;
#     };
#   }
#   => [ "frontend" "aeson" ]
{ lib }:

{ scope, local, all, packages }:

with (import ../common { inherit lib; });

scoped-packages {
  inherit scope local all packages;
  stated = tweaks: tweaks.fine-grained.enable;
}
