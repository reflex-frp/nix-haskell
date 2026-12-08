{ lib, ... }:

{
  options.patches.splitmix = {

    enable = lib.mkEnableOption "the splitmix patch for GHC's javascript backend";

    config = lib.mkOption {
      type = lib.types.raw;
      internal = true;
      readOnly = true;
      default = {
        packages.splitmix.patches = [ ./splitmix-js.patch ];

        # splitmix's testu01 test-suite names the testu01 C library, which a
        # Haskell package set cannot resolve when splitmix is built from source.
        # The suite is behind a manual flag and never built.
        nixpkgs.options.overrides = [
          (_: _: { testu01 = null; })
        ];
      };
    };

  };
}
