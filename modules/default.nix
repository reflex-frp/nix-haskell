{ ... }:

{

  imports = [
    ./common

    # Drivers
    ./haskell.nix
    ./nixpkgs

    ./cross

    ./compilers
    ./patches

    ./inputs.nix
    ./optimizations.nix
    ./overlays.nix
  ];

}
