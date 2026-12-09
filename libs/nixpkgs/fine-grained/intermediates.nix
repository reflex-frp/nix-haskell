# The plan of one package: a derivation whose output is a derivation. It
# configures the package as the package's own build does, then sandstone
# writes one derivation for each module and one that assembles them.
#
# Use `builtins.derivation`, not `stdenv.mkDerivation`. A builder-rpc-v0
# build gets no `$out`, and the stdenv setup stops without it.
#
# Example:
#
#   import ./intermediates.nix { inherit lib; } {
#     name = "frontend";
#     package = hp.frontend;
#     ghc = hp.ghc;
#     shim = <ghc shim>;
#     tool = <sandstone>;
#     configure-flags = "--enable-shared";
#     inherit pkgs;
#   }
#   => <derivation frontend-0.1-intermediates.drv>
{ lib }:

{ name, package, ghc, shim, tool, configure-flags, pkgs }:

let ghcCommand = "${ghc}/bin/${ghc.targetPrefix}ghc";

    buildEnvironment = import ../../fine-grained/build-environment.nix { inherit lib; } package;

    # The package's own `setupCompilerEnvironmentPhase` sets up what its
    # configure sees: tools on `PATH`, the database in `$packageConfDir`,
    # and its inputs' extra directories in `$configureFlags`. The database
    # stays outside the store, and the tool moves it in with its references.
    prepare = pkgs.writeShellScript "fine-grained-plan-${name}" ''
      # stdenv's setup builds the package's environment from its inputs.
      # It needs an `out`, which a builder-rpc-v0 build doesn't get.
      export out="$NIX_BUILD_TOP/unused-out"
      source "$stdenv/setup"

      set -eu
      export PATH="$PATH:${pkgs.coreutils}/bin:${ghc}/bin"

      if [ ! -d "$src" ]; then
        echo "a fine-grained build needs a source directory, and got: $src" >&2
        exit 1
      fi

      cd "$NIX_BUILD_TOP"

      configureFlags=""
      # The phase's default flags name the package's outputs, which the
      # plan lacks. The plan keeps only the extra directories from them.
      set +u
      eval "$setupCompilerEnvironmentPhase"
      set -u

      extraDirectories=""
      for flag in $configureFlags; do
        case "$flag" in
          --extra-include-dirs=*|--extra-lib-dirs=*|--extra-framework-dirs=*)
            extraDirectories="$extraDirectories $flag"
            ;;
        esac
      done

      cp -r --no-preserve=mode "$src" work
      cd work

      if [ -e Setup.hs ]; then
        setupSource=Setup.hs
      elif [ -e Setup.lhs ]; then
        setupSource=Setup.lhs
      else
        setupSource=Setup.hs
        echo 'import Distribution.Simple' > Setup.hs
        echo 'main = defaultMain' >> Setup.hs
      fi
      ${ghcCommand} --make -o Setup "$setupSource"

      ./Setup configure \
        --with-ghc=${shim}/bin/ghc \
        --with-ghc-pkg=${ghcCommand}-pkg \
        --package-db="$packageConfDir" \
        $extraDirectories \
        $planConfigureFlags

      # The tool reads the configured tree in the current directory.
      exec ${tool}/bin/fine-grained-plan
    '';

in builtins.derivation (buildEnvironment // {
  # Sandstone names its derivation from this name. The name must end in
  # `.drv`, because the output is a derivation.
  name = "${name}-${package.version}-intermediates.drv";

  # This derivation and the ones it writes run where the build runs, not
  # where a cross set's packages run.
  system = pkgs.stdenv.buildPlatform.system;

  builder = "${prepare}";

  # The package's own unpacked and patched source, with any revised cabal
  # file. A Hackage package's `src` is its tarball.
  src = pkgs.srcOnly package;
  setupCompilerEnvironmentPhase = package.drvAttrs.setupCompilerEnvironmentPhase;
  planConfigureFlags = configure-flags;

  ghc = ghc.outPath;

  # The module derivations name these with placeholders. Send them as
  # derived paths, not as built outputs.
  bash = "${builtins.unsafeDiscardOutputDependency pkgs.bash.drvPath}!out";
  coreutils = "${builtins.unsafeDiscardOutputDependency pkgs.coreutils.drvPath}!out";

  # Where the package's own build reads the tree that it restores.
  intermediatesSubdir = "share/haskell/${ghc.version}/${package.pname}-${package.version}/dist";

  requiredSystemFeatures = [ "builder-rpc-v0" ];

  __contentAddressed = true;
  outputHashMode = "text";
  outputHashAlgo = "sha256";
})
