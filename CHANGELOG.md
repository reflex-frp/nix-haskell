# Changelog

## Unreleased

### Added

- `overlays`, overlays on the whole config (`final: prev:`). Each overlay
  gets its own evaluation pass. Both drivers honor it.
- `inputs.pkgs`, the package set every driver builds with. `inputs.nix`
  builds it. Setting `inputs.nixpkgs` rebuilds it from that source, with the
  same overlays and config.
- `libs/common`, one attribute set of the shared helpers:
  `with (import "${nix-haskell-libs}/common" {});`. It holds the prelude,
  `message-prefix`, `build-phases`, `local-packages-selection`,
  `driver-names`, `scoped-options`, `thunk`, `thunks`, and `paths`, the
  files that nix-haskell imports from inside its inputs.
- The checks `upstream-paths`, which fails when an input no longer has a
  file in `paths`, and `condition-spec`.
- The checks `fine-grained-closure` and `fine-grained-no-recompile-<driver>`:
  under `fine-grained.enable = "all"`, the fine-grained example builds each
  dependency once, and its library compiles no module of its own. Both
  need `builtins.outputOf`. `fine-grained-plan` has a test suite that its
  build runs.
- `patches` and `compilers`, opt-in fixes and compilers that a project
  turns on everywhere, for one driver, or for one platform. The
  `shipped-spec` check covers which driver and platform each setting
  reaches.
- `content-addressed`, which builds packages content-addressed: `"off"`,
  `"local"` or `"all"`. It follows `fine-grained.enable` unless set.
  `packages.<name>.contentAddressed` decides for one package, and
  otherwise follows that package's `fine-grained.enable`.
- `packages.<name>.fine-grained.enable`, which decides for one package
  whether it is built module by module.
- Release rows in `examples/reflex-todomvc` for every scope of
  `content-addressed` and `fine-grained.enable`, and for a package that
  decides for itself. `--arg content-addressed true` adds the rows without
  fine-grained builds.
- `man` on a project's result: a command that shows the options with the
  project's own values. `man --set` shows only the options the project
  sets, and `man <option>` prints an option, or every option under it, in
  full. An option with entries is listed once for each entry.

### Changed

- For a compiler the project supplies, the haskell.nix driver also copies
  every boot package that the copied boot packages need in the compiler's
  database. `compiler.haskell-nix.extraNonReinstallablePkgs` now names only
  a package that only a package from the plan needs. The ghc-wasm-meta
  module names only `system-cxx-std-lib`.
- nixpkgs' hoogle builds the haskell.nix shell's hoogle index. The shell no
  longer builds hoogle with the project's compiler, and no longer pins
  hoogle 5.0.19.0 for GHC 9.14.
- `haskell-nix.options` passes haskell.nix only the options that are set,
  each with its own priority.
- The nixpkgs driver answers the `impl(ghc ..)` conditions of
  `source-repository-packages` from `compiler-version`. `flag(..)` and any
  other `impl(..)` still hold, with a warning.
- The manual shows haskell.nix's own `inputMap` description without its
  `# FIXME` line, and a short default for `evalPackages`.
- The ghc-wasm-meta module makes the bindist's `ghc --info` report the
  `ghc-internal` id of its own database, which cabal 3.18 checks.
- Fine-grained plans come from `tools/fine-grained-plan`, which writes the
  module derivations with sandstone's `Sandstone.CompileModules`, not from
  sandstone's `cabal-dyn-drv`. `fine-grained.tool` builds it. A module that
  turns on Template Haskell also gets the objects of the modules it imports
  and the package's files, and every module gets the package's headers and
  the files that CPP includes into it.
- A fine-grained plan holds every build way that Cabal compiles, the
  profiling way included, so a package with profiling libraries no longer
  compiles every module a second time. The drivers no longer warn about
  profiling.
- Pins: haskell.nix `8e273fa`, nixpkgs `ac588ef` (nixos-26.05),
  ghc-wasm-meta `8079eb96`, sandstone `790dbf7`
  (`cabal-sandstone-backend-wip`).

### Changed (breaking)

- `message-prefix.nix` and `build-phases.nix` moved from `libs/` into
  `libs/common/`. `shell-packages-selection.nix` is now
  `libs/common/local-packages-selection.nix`.
- A project turns on a shipped patch or compiler with an option, not an
  import. The `nix-haskell-patches` and `nix-haskell-compilers` arguments
  are gone, and so are `patch-module` and `under`.
  `(import "${nix-haskell-patches}/js/splitmix" { drivers = [ "haskell-nix" ]; })`
  is now `haskell-nix.patches.splitmix.enable = true`.
- `fine-grained.enable` takes `"off"`, `"local"` or `"all"`, not a
  boolean. `true` is now `"local"`, and `"all"` also builds every
  dependency module by module. `fine-grained.packages` is gone. A package
  decides for itself with `packages.<name>.fine-grained.enable`.
- `fine-grained.nix` and `fine-grained.run` are gone, because the pinned
  sandstone no longer pins a Nix. Run fine-grained builds on a Nix 2.36
  daemon with `ca-derivations` and `dynamic-derivations` on.
- `libs/nixpkgs/project-file.nix` no longer takes a `parser` argument.
- The haskell.nix driver's wasm wrapper in the shell is
  `wasm32-unknown-wasip1`, not `wasm32-unknown-wasi`. haskell.nix's
  nixpkgs now spells the wasi32 target that way. The ghc-wasm-meta
  bindist's wrapper stays `wasm32-wasi`.
- `native-ldflags-hook` is called with `{ ghcs }`, the cross compilers of
  the selected platforms, not with `{ platforms }`. Each driver calls it
  for its own shell. The common `shell.shellHook` no longer carries it.
  `libs/cross/native-ldflags-hook.nix` takes only `{ lib }`.
- `libs/nixpkgs/driver.nix` takes `native-ldflags-hook`.
- `targetKey` from `libs/compiler` takes the lib of the nixpkgs that made
  the platform first: `targetKey pkgs.lib platform`.

### Fixed

- `shell.withHoogle = false` had no effect in the haskell.nix driver. Its
  shell built hoogle and the documentation anyway.
- The haskell.nix driver found no `platforms.<name>` entry for a target
  that its own nixpkgs spells differently from the project's nixpkgs. The
  target then built with haskell.nix's own compiler, not the entry's (for
  example the ghc-wasm-meta bindist), and `platforms.<name>.packages` had
  no effect.
- The shell hook that keeps native and cross link flags apart read the
  target triples from the project's nixpkgs. In a haskell.nix shell, a
  target that haskell.nix's nixpkgs spells differently could keep its `-L`
  paths in the native `NIX_LDFLAGS`. The hook now reads the target
  prefixes from the cross compilers.
- On Nix 2.36, the daemon refused the derivation of each module that a
  fine-grained plan wrote, because its input paths were out of sorted
  order. Sandstone now sorts store paths as Nix does. A Nix 2.36 daemon
  with `ca-derivations` and `dynamic-derivations` on now runs the builds
  without `fine-grained.nix`.
- Under `fine-grained.enable = "all"`, a plan of a Hackage package stopped
  with "a fine-grained build needs a source directory", because such a
  package's source is a tarball. A plan now configures the package's own
  source, unpacked and patched, with its revised cabal file.
- A plan failed for a library with no modules of its own, such as
  happy-lib's, which only re-exports its sublibraries' modules. Its plan
  is now empty.
- Fine-grained builds failed at random with "builder failed due to
  signal 9", most often under load. A module's script ended in `cp`, which
  closes the build's log before it exits, and Nix kills a builder whose log
  has ended. Sandstone now ends every script with a shell builtin.
- A fine-grained plan failed for a package with a `./configure` script or
  pkg-config dependencies, because it configured without the package's
  build environment. A plan now sources stdenv's setup with the package's
  inputs.
- Restoring a plan replaced `dist/build`, where Cabal 3.14 and later runs
  a package's configure script, so the files that the script wrote there
  were lost. The restore now copies into `dist/build`. The nixpkgs driver
  restores through `preBuild`, as the haskell.nix driver does, not through
  mkDerivation `previousIntermediates`.
- The nixpkgs driver's plan compiled `Setup.hs` for a package that ships
  `Setup.lhs`.
- A module that includes a file by a path with `..` failed to compile in
  a fine-grained build, because its compile derivation lacked the file.
- Under `fine-grained.enable = "all"`, the haskell.nix driver built every
  dependency twice: once for the project, and once plain for the plans.
  Plans now read each package's database from the final project.
- The nixpkgs driver's plans configured without what the package's
  `setupCompilerEnvironmentPhase` sets up, such as hscolour on `PATH` and
  its inputs' extra include and library directories. Modules that use CPP
  then saw another `cabal_macros.h` and compiled again. A plan now runs
  that phase and configures with its database and directories.

## Release 1.0

### Added

- A `nixpkgs` driver: builds the project with the Haskell infrastructure of
  nixpkgs (`haskell.packages.<compiler>`, `callCabal2nix`, `shellFor`).
  Driver knobs live under `nixpkgs.options`. The result is at
  `(nix-haskell m).nixpkgs.project` and `project.nixpkgs`. `compiler`
  defaults to `ghc912` for this driver.
- Driver-neutral common options `ghcOptions`, `cabalProject`,
  `cabalProjectLocal`, `cabalProjectFileName`, `extraCabalProject`,
  `inputMap`, `sha256map` and `packages.<name>.*`:
  `flags`, `patches`, `ghcOptions`, `configureFlags`, `setupBuildFlags`,
  `setupHaddockFlags`, `doCheck`, `doHaddock`, `doCoverage`, `doHoogle`,
  `doHyperlinkSource`, `doQuickjump`, `dontStrip`,
  `enableDeadCodeElimination`, `enableLibraryProfiling`, `enableProfiling`,
  `profilingDetail`, `enableShared`, `enableStatic`,
  `enableSeparateDataOutput`, `enableLibraryForGhci`, `hardeningDisable`,
  `src` and the phase hooks (`preUnpack` through `postInstall`).
- `clean-src-ignore-files`, the ignore files read when `src` is filtered.
  Only the tree's own `.gitignore` was read before, and a nested one could
  not be named.
- A per-driver `translation` table (internal) recording how every common
  option is honored, and flake `checks`:
  `translation-totality`, `every-option-<driver>`, `hello-<driver>`.
- The common options are mirrored under each driver namespace, seeded from
  the project-wide values, so any common option can be overridden for one
  driver only (e.g. `nixpkgs.packages.<name>.flags`).
- `examples/hello`, buildable with both drivers.
- Compilers from outside the drivers' package sets, described by the
  `compiler` option: a bindist or cross toolchain, with the attributes the
  drivers read off a compiler, and the C toolchain it was configured with.
  Everything built with such a compiler is pointed at that toolchain. The
  haskell.nix driver passes the toolchain as configure flags and attaches
  `cachedDeps` to a compiler package. The nixpkgs driver builds a cross
  package set whose toolchain it is, through `replaceCrossStdenv`.
- `nixpkgs.pkgsCross`, the cross package sets `projectCross` builds from.
- `nixpkgs.options.cross-package-defaults`, what is relaxed for every
  package of a cross set the driver builds itself: version bounds,
  documentation and profiling libraries. Tests and benchmarks are not among
  them, since nothing in such a set can run what it builds.
- `platforms.<platform>.packages`, per-package customization for one cross
  platform, merged over the project-wide `packages`. It expresses a cabal
  file's platform conditional for the nixpkgs driver, which has no solver
  to follow one. The flags reach the point where a package's dependencies
  are computed, so a backend the target cannot build is never depended on.
  The haskell.nix driver applies an entry in the project whose target is
  that platform.
- Bundle optimizers, for what a driver hands back from a cross build: a
  wasm binary through `wasm-opt` plus a strip of its custom sections, a
  `.jsexe` through closure-compiler, and the `ghc_wasm_jsffi.js` that
  `post-link.mjs` reads out of a wasm binary. The flags are the tools' own,
  under `wasm-opt` and `closure-compiler`. Five layers can state them, from
  one executable of a package on one cross target down to the tool's own
  defaults. `wasm-optimize`, `js-optimize` and `wasm-jsffi` apply them to
  an artifact named directly.
- `platforms.<platform>.packages.<package>.bundles` and the same under
  `components.exes.<exe>`: the artifact a driver built for that target,
  optimized, with its jsffi bindings beside it. Read through a driver,
  which is the only thing that knows what it built.
- `<driver>.cross-compiler` and `<driver>.cross-exe`, the compiler a driver
  builds a cross target with and what it builds an executable into. Nothing
  then needs to know that one driver keeps components under
  `hsPkgs.<package>.components.exes.<exe>` and the other one derivation per
  package. `<driver>.compiler-version` answers what each builds against.
  That is not always the same compiler: the drivers mirror `compiler`
  separately and fall back to different ones of their own.
- `nixpkgs.options.exact-configuration`: tell Cabal every direct dependency
  and every flag, so it resolves nothing itself and reads no version bound.
  Without it, this driver enforces bounds written before the compiler in
  hand, and `jailbreak` cannot lift one stated inside a conditional stanza.
- `packages.<name>.components.exes.<exe>`, which carries an executable's
  own optimizer settings and, for the haskell.nix driver, installs its
  `.jsexe` beside the bundled `bin/<exe>` that driver installs on its own.
  The nixpkgs builder copies the directory out already.
- `modules/compilers`, imported like `modules/patches` through the
  `nix-haskell-compilers` argument, with `ghc-wasm-meta` as its first
  entry: ghc-wasm-meta's wasm GHC and wasi-sdk, keyed on a GHC series.
- A `ghc-wasm-meta` pin, and `haskell-nix-wasm-meta` / `nixpkgs-wasm-meta`
  outputs in `examples/reflex-todomvc` building the wasm target with its
  GHC 9.12 bindist through either driver.
- Wasm cross tools in the nixpkgs driver's shell, so
  `nixpkgs.shell.crossPlatforms` takes a wasm target as well as a
  javascript one. The driver builds the wrapped cross compiler itself,
  because nixpkgs' `ghcWithPackages` cannot wrap a relocatable bindist. The
  package database stays where the compiler keeps it.
- Every step of the nixpkgs driver is an option under `nixpkgs.options`,
  with what the driver did before as its default, so a project replaces
  one step and keeps the rest:
  - `discover-packages`, `project-text`, `evaluate-condition` and
    `fetch-stanza-source` read the project
  - `haskell-packages-for`, `cabal2nix-options`, `package-steps`,
    `exact-configuration-hook` and `project-overlays` build the package set
  - `resolve-shell-tool`, `cross-ghc-env` and `shell-arguments` assemble
    the shell

  Between them they reach what nothing else could:
  - a cabal2nix flag the driver never emits
  - an overlay ordered before the generated ones
  - a shell field edited rather than overwritten
  - a truthful answer to an `impl(ghc >= ...)` condition
  - a package layout discovery cannot see
  - the package set of every cross platform rather than the native one
    alone
- `haskell-nix.stages.src`, `haskell-nix.stages.source-repository-packages`
  and `haskell-nix.stages.hackage`: what the haskell.nix driver generates
  before handing the project over. Each carries typed fields and can be
  replaced on its own. They were internal and read-only before.
- `haskell-nix.default-compiler` and `nixpkgs.default-compiler`: the
  compiler name a driver falls back to, `ghc914` and `ghc912`, which were
  written into the drivers.
- `cross-wrappers` and `native-ldflags-hook`: the wrapper scripts a shell
  gets for a cross compiler, and the hook that keeps native and cross link
  flags apart. Both drivers call the same two options.
- A project can add a cross target of its own. `cross/target-module.nix`
  takes a whole row as well as the name of a bundled one, and the row
  registers for the `bundles.<exe>.optimized` dispatch. A row brings its
  own optimizer settings and run function, and can opt out of Node.js in
  the shell. The README has a worked example.
- `bundle-optimizers` on every settings layer: settings for an optimizer
  this library does not bundle, keyed by tool name, so a target of a
  project's own resolves its settings through the same five layers.
- `optimizations.extra`, GHC flags by literal spelling, for the ones the
  module does not name.
- `compiler.toolchain.extra`, further `--with-<tool>` flags for a toolchain
  that carries more than cc, ar, ld and strip.
- `nixpkgs.options.package-arguments`, mkDerivation arguments per package,
  for arguments and phase hooks the `packages` fields do not name.
- Examples on the options that teach a shape: the per-package fields, the
  optimizer flag lists, the compiler and toolchain, the shell, the cabal
  project text, and every function-valued option.
- `fine-grained`, a common option that builds the packages it names one
  module at a time, on both drivers. Sandstone, pinned at `pins/sandstone`,
  writes one content-addressed derivation for each module through Nix
  dynamic derivations, and the package's own build restores them and only
  links: the nixpkgs driver through mkDerivation `previousIntermediates`,
  the haskell.nix driver through a `preBuild` restore on the library
  component of a re-evaluated project. Off by default: it reads
  `builtins.outputOf`, and it builds only on a Nix that carries dynamic
  derivations and the `builder-rpc-v0` system feature, which
  `fine-grained.nix` provides. `examples/fine-grained` carries a wrapper
  that runs a build with that Nix, and a library each driver builds.
- `packages.<name>.previousIntermediates`, compiled modules of an earlier
  build to resume from, restored before `Setup build`. The nixpkgs driver
  restores the whole package's tree, and the haskell.nix driver the
  library component's. A fine-grained plan replaces the value for the
  packages it selects.

### Changed (breaking)

- `compiler-nix-name` is now the `compiler` submodule: `compiler.name` for
  one of the driver's own compilers, `compiler.package` and the fields
  around it for one from outside them, and `compiler.platforms.<platform>`
  for a cross target's own. Fields only one driver reads sit under that
  driver's key (`compiler.haskell-nix.{libDir,extraNonReinstallablePkgs}`,
  `compiler.nixpkgs.{haskellCompilerName,enableExternalInterpreter}`). The
  `nixpkgs.compiler` escape hatch is the mirror of the same option.
- Driver defaults of common options now sit between the mirror seeds and
  the declaration defaults, so a project-wide definition reaches every
  driver. Before, the nixpkgs driver's `ghc912` default silently beat a
  top-level `compiler-nix-name`, and the mirrors reverted a top-level
  `shell.tools.cabal` to `latest`.
- A driver's mirror now seeds only the fields the project defined. A driver
  default therefore reaches every field the project left alone, at any
  depth. Before, defining one field of a submodule option seeded the whole
  submodule, which defeated driver defaults on its other fields and set
  read-only sub-options twice.
- The result attrset: `(nix-haskell m).nixpkgs` is now the nixpkgs driver.
  The raw package set moved to `(nix-haskell m).pkgs`.
- haskell.nix-specific options moved under the driver namespace, without
  aliases. See the migration table in the README:
  - `overrides` and `extraSrcFiles` are now `haskell-nix.<same>`.
  - `cabalProjectFreeze`, `index-state`, `extra-hackages`,
    `extra-hackage-tarballs`, `pkg-def-extras` are now
    `haskell-nix.options.<same>`.
  - haskell.nix-only shell options (`withHaddock`, `exactDeps`, ...) are
    now `haskell-nix.options.shell.<same>`.
- The common `shell` submodule is declared natively (no longer typed by
  haskell.nix's shell module): `packages`, `tools`, `buildInputs`,
  `nativeBuildInputs`, `shellHook`, `withHoogle`, `crossPlatforms`.
  `shell.withHoogle` now defaults to `false`.
- `modules/patches/*` are functions over an optional `drivers` list
  selecting the drivers the patch applies to. null (the default) applies it
  to all.
- The `optimizations` module writes the common `ghcOptions` option.
- The generated manual no longer documents haskell.nix's per-package
  `modules.*` option tree. Those options are set through
  `haskell-nix.overrides` and documented by haskell.nix itself.
- The `nixpkgs` pin is a nix-thunk instead of a git submodule.
- `libs/` is grouped into directories, so an import through the
  `nix-haskell-libs` argument moves with it:
  - `cross-*.nix` and `wasm-jsffi.nix` to `cross/` (`platform`, `targets`,
    `target-module`, `wrappers`, `wasm-jsffi`, `native-ldflags-hook`)
  - the bundle optimizer files and both tool directories to
    `bundle-optimizer/`
  - `compiler.nix` and `toolchain-tools.nix` to `compiler/`
  - `driver-common.nix`, `driver-default.nix`, `translation.nix` and
    `option-names.nix` to `driver/` (as `common`, `priority`,
    `translation`, `option-names`)
  - `src-driver.nix` and `hackage-driver.nix` to `haskell-nix/`
  - `modules/common.nix` to `modules/common/`, one file per group of
    options
- `libs/nixpkgs/driver.nix` no longer takes the project's `config`. It
  takes the values it needs (`common`, `options`, `haskell-nix-src`,
  `haskell-nix`, `cross-wrappers`), so everything under `libs/` is a
  function over its arguments and reads no module configuration.
  `libs/nixpkgs/project-file.nix` builds haskell.nix's parser itself from
  `haskell-nix-src`. Passing a `parser` still replaces it.
