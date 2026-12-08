# Seeds: a value put into a driver mirror's option at priority 1400, down
# to the fields the value names. Descent follows the declared sub-options,
# so a seed only lands where an option exists to receive it.
#
# Example:
#
#   seed.value options.nixpkgs.packages { splitmix.patches = [ ./a.patch ]; }
#   => { splitmix.patches = mkOverride 1400 [ ./a.patch ]; }
{ lib }:

with lib;
with (import ../common { inherit lib; });

let seed = mkOverride 1400;

    # A submodule's own settable options, which are what a definition of
    # it can name.
    subOptions = type:
      filterAttrs (name: option: name != "_module" && is-settable option)
        (type.getSubOptions []);

    # The definitions that can carry a path below them. A derivation is an
    # attrset too, and is a value rather than a path.
    pathDefs = defs: filter (def: isAttrs def && ! isDerivation def) defs;

    namedIn = defs: name: any (def: def ? ${name}) (pathDefs defs);

    defsUnder = defs: name: catAttrs name (pathDefs defs);

    seedOption = option: defs: value:
      let kind = submodule-type option.type;
      in  if kind.isSubmodule
            then seedFields (subOptions option.type) defs value
          else if kind.isAttrsOfSubmodule
            then
              let keys = filter (namedIn defs) (attrNames value);
              in genAttrs keys
                   (key: seedFields (subOptions kind.elemType) (defsUnder defs key) value.${key})
          else seed value;

    seedFields = fields: defs: value:
      mapAttrs
        (name: option: seedOption option (defsUnder defs name) value.${name})
        (filterAttrs (name: _: namedIn defs name) fields);

in {

  # A value seeded into `option`, given the definitions it came from.
  option = seedOption;

  # A value seeded into `option`, as its only definition.
  value = option: value: seedOption option [ value ] value;

}
