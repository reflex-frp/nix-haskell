{ lib, pkgs, ... }:

{
  options.patches.jsaddle-wasm = {

    enable = lib.mkEnableOption "the jsaddle-wasm `initialSyncDepth` patch";

    config = lib.mkOption {
      type = lib.types.raw;
      internal = true;
      readOnly = true;
      default = {
        packages.jsaddle-wasm.patches = [ ./jsaddle-wasm-initialSyncDepth.patch ];

        # nixpkgs records the dependencies jsaddle-wasm's cabal file declares
        # for the build platform. The dependency it asks for only under wasm32
        # is therefore missing from the package database it is configured
        # against.
        nixpkgs.options.overrides = [
          (self: super: {
            jsaddle-wasm = pkgs.haskell.lib.compose.addBuildDepend
              self.parser-regex super.jsaddle-wasm;
          })
        ];
      };
    };

  };
}
