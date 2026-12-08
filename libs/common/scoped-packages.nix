# The packages that a project-wide scope covers, where what a package
# states for itself decides over the scope. The scope:
# - `"off"`: none
# - `"local"`: the names in `local`
# - `"all"`: the names in `all`, which is read for this scope only
#
# `stated` reads a `packages` entry: `true` or `false` decides, and `null`
# follows the scope.
#
# Example:
#
#   scoped-packages {
#     scope = "off";
#     local = [ "frontend" ];
#     all = <not read>;
#     packages = { aeson.enable = true; };
#     stated = tweaks: tweaks.enable;
#   }
#   => [ "aeson" ]
{ lib }:

{ scope, local, all, packages, stated }:

let inScope = {
      off = [];
      inherit local all;
    }.${scope};

    own = name:
      if packages ? ${name}
      then stated packages.${name}
      else null;

    covered = name:
      let value = own name;
      in if value != null
         then value
         else lib.elem name inScope;

in lib.filter covered (lib.unique (inScope ++ lib.attrNames packages))
