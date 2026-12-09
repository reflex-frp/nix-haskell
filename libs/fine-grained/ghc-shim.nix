# The compiler that a plan's configure records. It saves the arguments of
# each `--make` call, one way each, to `ghc-args-<n>.bin` in call order, and
# compiles nothing for it. Setup then goes on to its next way, and fails
# once it links. Other calls pass through.
#
# Example:
#
#   import ./ghc-shim.nix { inherit pkgs; ghc = hp.ghc; }
#   => <derivation ghc-shim> carrying bin/ghc
{ pkgs, ghc }:

pkgs.writeShellScriptBin "ghc" ''
  for argument in "$@"; do
    if [ "$argument" = --make ]; then
      call=0
      while [ -e "ghc-args-$call.bin" ]; do
        call=$((call + 1))
      done
      for dumped in "$@"; do
        printf '%s\0' "$dumped"
      done > "ghc-args-$call.bin"
      exit 0
    fi
  done

  exec ${ghc}/bin/${ghc.targetPrefix}ghc "$@"
''
