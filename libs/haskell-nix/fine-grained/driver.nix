# The fine-grained driver of the haskell.nix side: every selected
# package's library component resumes from a sandstone plan through
# `preBuild`. Every argument is a resolved value:
#
# - `fine-grained`: the option values
# - `packages`: the per-package fields, whose `fine-grained.enable`
#   decides over the scope
# - `project`: the project evaluated without the module this returns
# - `haskellLib`: haskell.nix's own lib
# - `pkgs`: the package set the plans' tools come from
#
# The plans read `project`, whose components differ from the final ones
# only by the restore hook, so the flags agree exactly.
#
# Example:
#
#   import ./driver.nix { inherit lib; } {
#     fine-grained = config.fine-grained;
#     packages = config.haskell-nix.packages;
#     project = <the plain project>;
#     haskellLib = config.haskell-nix.lib;
#     pkgs = config.haskell-nix.nixpkgs;
#   }
#   => { names = [ "frontend" ];
#        module = <a haskell.nix module restoring frontend's library>;
#      }
{ lib }:

{ fine-grained, packages, project, haskellLib, pkgs }:

with (import ../../common { inherit lib; });

let prefix = message-prefix { driver = "haskell.nix"; };

    restore-intermediates = import ../restore-intermediates.nix { inherit lib; };

    pkgSet = project.pkg-set.config;

    planDefined = project.pkg-set.options.plan-json.isDefined;

    ghc = pkgSet.ghc.package;

    hasLibrary = entry:
      (entry.components or { ${entry.component-name or "lib"} = {}; }) ? lib;

    # Every library the plan builds. The compiler's own are pre-existing.
    libraries = lib.filter
      (entry: entry.type == "configured" && hasLibrary entry)
      pkgSet.plan-json.install-plan;

    localLibraries = lib.filter (entry: entry.style == "local") libraries;

    libraryEntry = name:
      lib.findFirst (entry: entry.pkg-name == name)
        (throw (prefix ("fine-grained builds select a package the"
          + " project's plan builds no library for: ${name}")))
        libraries;

    generated = name:
      pkgSet.packages.${(libraryEntry name).id}.cabal-generator != null;

    hpackCost = name: prefix ("fine-grained builds skip `${name}`: its"
      + " cabal file is generated, and a plan configures the source as"
      + " it stands. Set `packages.${name}.fine-grained.enable = true`"
      + " to keep it.");

    # A plan configures the source as it stands, so a generated cabal
    # file defeats it. The scope skips such a package. A package that
    # enables itself keeps it, plan and all.
    discovered = lib.filter
      (name: !generated name || lib.warn (hpackCost name) false)
      (lib.unique (map (entry: entry.pkg-name) localLibraries));

    # A stack project defines no `plan-json`, so the scope selects nothing
    # there, and a package that enables itself throws through `libraryEntry`.
    planned = names: if planDefined then names else [];

    nonLocal = map (entry: entry.pkg-name) (lib.filter (entry: entry.style != "local") libraries);

    names = import ../../fine-grained/packages.nix { inherit lib; } {
      scope = fine-grained.enable;
      local = planned discovered;
      all = planned (lib.unique (discovered ++ nonLocal));
      inherit packages;
    };

    plan = name:
      let entry = libraryEntry name;
          package = pkgSet.packages.${entry.id};
          component = package.components.library;
          built = pkgSet.hsPkgs.${entry.id};

          # The call the component's own build configures with, so the
          # database and the dependency flags agree with it.
          configFiles = pkgSet.hsPkgs.makeConfigFiles {
            inherit component;
            inherit (package.package) identifier;
            fullName = "${name}-lib-${name}-${package.package.identifier.version}";
            flags = package.flags;
            needsProfiling = component.enableProfiling || component.enableLibraryProfiling;
            enableDWARF = component.enableDWARF
              && pkgs.stdenv.hostPlatform.isLinux
              && !pkgs.stdenv.hostPlatform.isMusl;
            prebuilt-depends = pkgSet.prebuilt-depends;
          };

          # The directory the plan configures in, under the root of the
          # component's own cleaned source.
          cleanSrc = haskellLib.rootAndSubDir
            (haskellLib.cleanCabalComponent package.package component "lib-${name}" built.src);

          # The tree the component's own build configures: unpacked,
          # patched, and with any revised cabal file. The copy keeps the
          # whole root, because `prePatch` changes into the subdirectory.
          prepared = (pkgs.srcOnly built.components.library).overrideAttrs {
            installPhase = ''cp -pr -- "$NIX_BUILD_TOP/$sourceRoot" "$out"'';
          };

          configure-flags = fine-grained.configure-flags {
            inherit name component ghc pkgs;
          };

      in fine-grained.intermediates {
           inherit name pkgs ghc configure-flags;
           version = package.package.identifier.version;
           src = prepared;
           subdir = cleanSrc.subDir;
           setup = "${built.setup}/bin/${built.setup.exeName}";
           config-files = configFiles;
           build-flags = component.setupBuildFlags;
           shim = fine-grained.ghc-shim { inherit pkgs ghc; };
           tool = fine-grained.tool;
         };

    wrap = name:
      let package = pkgSet.packages.${(libraryEntry name).id};
      in {
        # mkForce: the restore replaces any other definition of the
        # library's `preBuild`, a `previousIntermediates` restore among
        # them, and re-includes the package-level hook itself.
        components.library.preBuild = lib.mkForce (restore-intermediates {
          inherit ghc;
          pname = name;
          user-hook = package.preBuild;
          intermediates = builtins.outputOf (plan name).outPath "out";
        });
      };

    # Baked data behind one guard. haskell.nix evaluates the same module
    # list once per cross target, and only the native one restores.
    module = { pkgs, ... }: {
      config = lib.mkIf (pkgs.stdenv.hostPlatform == pkgs.stdenv.buildPlatform) {
        packages = lib.genAttrs names wrap;
      };
    };

in { inherit names module; }
