# The `content-addressed` option: which package builds are content-addressed.
{ lib, config }:

with lib;
with (import ../../libs/common { inherit lib; });

{

  content-addressed = mkOption {
    type = types.enum [ "off" "local" "all" ];
    default = config.fine-grained.enable;
    defaultText = fenced-code ''config.fine-grained.enable'';
    description = ''
      Which packages to build content-addressed, which needs Nix's
      `ca-derivations`:

      - `"off"`: none
      - `"local"`: the project's local packages
      - `"all"`: the local packages and every package they depend on

      `packages.<name>.contentAddressed` decides for one package.
    '';
  };

}
