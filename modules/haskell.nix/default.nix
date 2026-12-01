# The haskell.nix driver, assembled from the fragment files beside this
# one. Each fragment is a pure function over the context it needs.
#
# Everything haskell.nix-specific lives under the `haskell-nix` namespace:
#
# - project options, set through `haskell-nix.options`
# - driver conveniences (`overrides`, `extraCabalProject`,
#   `extraSrcFiles`), directly under `haskell-nix`
# - `haskell-nix.translation`, recording how every common option maps onto
#   haskell.nix
#
# The translation table populates `haskell-nix.options`, and every common
# option needs an entry in it, or evaluation fails.

{ config, options, lib, pkgs, system, ... }:

with lib;
with (import ../../libs/common { inherit lib; });

let cfg = config."haskell-nix";

    # The common options, re-declared under this driver's namespace and
    # seeded from the top-level values, so setting
    # `haskell-nix.packages.foo.flags` overrides the common value for this
    # driver only. The driver reads all common configuration through the
    # mirror.
    common = import ../../libs/driver/common.nix {
      inherit lib pkgs cfg;
      driver = "haskell.nix";
      topConfig = config;
      topOptions = options;
    };

    compilers = common.compilers;
    compiler = compilers.native;

    srpStanzaLines = cfg.stages.source-repository-packages.cabalProject;

    optionDefaultPriority = (mkOptionDefault null).priority;

    projectOptions = filterAttrs (_: isOption) options."haskell-nix".options.valueMeta.configuration.options;

    setProjectOptions = filterAttrs (_: option: option.highestPrio < optionDefaultPriority) projectOptions;

    projectDefinitions = mapAttrs (name: option: mkOverride option.highestPrio (withHlsUnitIds name option.value)) setProjectOptions;

    # haskell.nix can generate non-unique unit IDs, ultimately leading to
    # undefined symbol errors from HLS when using Template Haskell. So we force
    # HLS dependencies to have distinct IDs. We can remove this workaround when
    # we switch to haskell.nix's v2 builder.
    withHlsUnitIds = name: value:
      if name == "shell" && value ? tools.haskell-language-server
      then value // {
        tools = value.tools // {
          haskell-language-server = toolModules value.tools.haskell-language-server
            ++ [ { modules = [ { configureFlags = [ "--ipid=\\$pkgid-hls" ]; } ]; } ];
        };
      }
      else value;

    # haskell.nix builds shell tools in their own projects, keyed only by
    # `compiler-nix-name` (default selection: `haskell-nix.compiler.<name>`).
    # A compiler package's own name is generally absent there, so the driver
    # pins tools to its compiler of the same version instead. Priority
    # 1099: above haskell.nix's own injection (1100), below user definitions.
    # A tool spec is a version string, a module, or a list of modules.
    toolModules = spec:
      if isString spec then [ { version = spec; } ]
      else if isList spec then spec
      else [ spec ];
    withToolCompiler = spec:
      if compiler.package == null then spec
      else toolModules spec ++ [ { compiler-nix-name = mkOverride 1099 compiler.stockName; } ];

in {

  options."haskell-nix" = common.options
    // common.interface (import ./interface.nix { inherit lib cfg compiler; })
    // import ./input.nix { inherit lib config system; }
    // {

      default-compiler = mkOption {
        type = types.str;
        default = "ghc914";
        description = ''
          The `compiler.name` this driver falls back to when no
          `compiler.package` is set. A project's own `compiler.name`
          overrides it.
        '';
        example = "ghc910";
      };

      overrides = mkOption {
        type = types.listOf types.unspecified;
        default = [];
        description = ''
          haskell.nix `modules` to add to the project. Use it for anything
          the common options do not cover. Two definitions concatenate
          rather than replace one another.
        '';
        example = fenced-code ''[ { packages.my-dep.flags.debug = true; } ]'';
      };

      extraSrcFiles = mkOption {
        type = types.attrs;
        default = {};
        description = ''
          Files from the project source to add to component builds, in
          haskell.nix's `extraSrcFiles` shape: `library.extraSrcFiles`,
          `exes.<name>.extraSrcFiles`, and so on.
        '';
        example = { library.extraSrcFiles = [ "static/style.css" ]; };
      };

      project = mkOption {
        default = config.haskell-nix.haskell-nix.project projectDefinitions;
        # `apply` rather than the default, so an overridden project passes
        # through the same wraps.
        apply = p:
          let fineGrained = import ../../libs/haskell-nix/fine-grained/driver.nix { inherit lib; } {
                fine-grained = cfg.fine-grained;
                project = p;
                haskellLib = cfg.lib;
                pkgs = cfg.nixpkgs;
              };

              # `appendModule` returns the project unflattened, so the
              # package attributes are put back beside it.
              wrapped =
                if cfg.fine-grained.enable && fineGrained.names != []
                then let q = p.appendModule { modules = [ fineGrained.module ]; };
                     in q.hsPkgs // q
                else p;

              # nixpkgs' hoogle builds the index, so hoogle never builds
              # with the project's compiler.
              hoogleIndex = import ../../libs/haskell-nix/hoogle-index.nix { pkgs = cfg.nixpkgs; } {
                ghc = wrapped.shell.ghc;
              };

              shellWithHooks = wrapped.shell.overrideAttrs (old: {
                shellHook = old.shellHook + cfg.shell.shellHook;
                nativeBuildInputs = old.nativeBuildInputs ++ optional cfg.shell.withHoogle hoogleIndex;
              });
          in wrapped // { shell = shellWithHooks; };
        defaultText = fenced-code ''
          config.haskell-nix.haskell-nix.project
            (the haskell-nix.options that are set, each with its own priority)
        '';
        description = ''
          The built project as haskell.nix returns it: `hsPkgs`, `shell`,
          `projectCross` per cross platform, `plan-nix`, and the rest. A
          replacement value must be a haskell.nix project too: it answers
          `appendModule`, `shell` and `pkg-set`.

          The shell is haskell.nix's own, with the common `shell.shellHook`
          appended and `shell.withHoogle` applied. Both go through
          `overrideAttrs`, so neither is evaluated unless the shell is.

          With `fine-grained` on and selecting a package, the project is
          re-evaluated with a module restoring each selected library from
          its plan. The plans read the project as set here, whose
          components differ from the final ones only by that restore.
        '';
        type = types.raw;
      };

    }
    // import ./stages.nix { inherit lib pkgs config cfg srpStanzaLines; }
    // import ./translation.nix {
         inherit lib pkgs config cfg compiler compilers srpStanzaLines withToolCompiler;
       }
    // import ./project-options.nix { inherit lib config cfg; };

  config = mkMerge (common.mirror-config {
    namespace = "haskell-nix";
    defaultCompiler = cfg.default-compiler;
  } ++ [

    {
      haskell-nix.options = mkMerge (
        [
          { hsPkgs = mkDefault null; }
          { modules = cfg.overrides; }
          (mkIf (cfg.extraSrcFiles != {}) {
            modules = [ { packages.${cfg.name}.components = cfg.extraSrcFiles; } ];
          })
        ]
        ++ map (t: mkIf (t.set != null) t.set) (attrValues cfg.translation)
      );
    }

    {
      # This driver's own fine-grained steps. Driver defaults, so a
      # top-level definition or a `haskell-nix.fine-grained` one wins.
      haskell-nix.fine-grained = {
        configure-flags = common.mkDriverDefault
          (import ../../libs/haskell-nix/fine-grained/configure-flags.nix { inherit lib; });
        intermediates = common.mkDriverDefault
          (import ../../libs/haskell-nix/fine-grained/intermediates.nix { inherit lib; });
      };
    }

  ]);

}
