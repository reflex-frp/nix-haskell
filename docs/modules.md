## packages



Per-package customization, keyed by cabal package name\. A driver
ignores an entry for a package that is not in the final package
set, and warns about nothing, so a platform-conditional package can
be customized unconditionally\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```



*Example:*

```
{
  splitmix.patches = [ ./splitmix-js.patch ];
  reflex-dom-core.doCheck = false;
  my-app.flags.production = true;
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableDeadCodeElimination



Whether to eliminate unused code at link time\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableLibraryForGhci



Whether to build a pre-linked object of the library for loading into GHCi\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableLibraryProfiling



Whether to build the package’s library with profiling support\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableProfiling



Whether to build the whole package with profiling support\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableSeparateDataOutput



Whether to install the package’s data files into a separate output\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableShared



Whether to build a shared library\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.enableStatic



Whether to build a static library\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.bundle-optimizers



Settings layers for optimizer tools a project registered through an
imported cross-target module: tool name, then field, then value\.
The bundled tools use their typed ` wasm-opt ` and ` closure-compiler `
options beside this instead\. A field absent here states nothing\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  probe-opt = {
    level = 2;
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of absolute path)



*Default:*

```nix
null
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.closure-compiler\.level



The ` --compilation_level ` closure-compiler runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
null
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components



Per-component customization, grouped by the component kind
cabal uses\. Only executables carry anything so far\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes



Bundle optimizer settings for one executable of the
package, keyed by the name cabal gives it\. They sit under
an executable rather than the package, because a bundle
belongs to one linked executable\. A package can carry
several\.

Naming an executable here also tells the haskell\.nix
driver to install that executable’s ` .jsexe ` directory,
which it otherwise leaves in the build tree\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.bundle-optimizers



Settings layers for optimizer tools a project registered through an
imported cross-target module: tool name, then field, then value\.
The bundled tools use their typed ` wasm-opt ` and ` closure-compiler `
options beside this instead\. A field absent here states nothing\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  probe-opt = {
    level = 2;
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of absolute path)



*Default:*

```nix
null
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.level



The ` --compilation_level ` closure-compiler runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
null
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.level



The ` -O ` level wasm-opt runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
null
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.configureFlags



Extra flags passed to ` Setup configure `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.contentAddressed



Whether to build the package content-addressed, which needs Nix’s ` ca-derivations `\. The default follows this package’s ` fine-grained.enable `, then the top-level ` content-addressed `\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doCheck



Whether to run the package’s test suites\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doCoverage



Whether to generate a coverage report for the package\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doHaddock



Whether to build the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doHoogle



Whether to generate a hoogle index for the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doHyperlinkSource



Whether to generate hyperlinked source code alongside the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.doQuickjump



Whether to generate the quickjump index of the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.dontStrip



Whether to leave the produced binaries unstripped\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.fine-grained



Fine-grained builds for this package\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.fine-grained\.enable



Whether to build this package module by module\. ` null ` follows
the top-level ` fine-grained.enable `\. Under ` platforms ` it has no
effect, because cross platforms are never built this way\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.flags



Cabal flag assignments for the package (` true ` enables,
` false ` disables)\.



*Type:*
attribute set of boolean



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  use-warp = true;
  webkit2gtk = false;
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.ghcOptions



GHC flags for this package only\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-Wall"
  "-Werror"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.hardeningDisable



Hardening flags to disable when building the package\. ` null ` leaves the default in place\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "format"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.patches



Patches applied to the package source\.



*Type:*
list of absolute path



*Default:*

```nix
[ ]
```



*Example:*

```
[ ./splitmix.patch ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postBuild



Shell code run after the
build phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postCheck



Shell code run after the
check phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postConfigure



Shell code run after the
configure phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postHaddock



Shell code run after the
haddock phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postInstall



Shell code run after the
install phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postPatch



Shell code run after the
patch phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.postUnpack



Shell code run after the
unpack phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preBuild



Shell code run before the
build phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preCheck



Shell code run before the
check phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preConfigure



Shell code run before the
configure phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preHaddock



Shell code run before the
haddock phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preInstall



Shell code run before the
install phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.prePatch



Shell code run before the
patch phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.preUnpack



Shell code run before the
unpack phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.previousIntermediates



Compiled modules of an earlier build to resume from: a path
carrying ` share/haskell/<ghc-version>/<pname>-<version>/dist/build `,
which the build restores before ` Setup build `\. Modules ghc
accepts are not compiled again\. ` fine-grained ` sets this to a
plan’s output for the packages it selects, over a value set
here\.

The nixpkgs driver builds a package as one derivation and
restores the whole tree\. The haskell\.nix driver builds per
component and restores the library’s, the only component
whose build the tree holds\.



*Type:*
null or string or package



*Default:*

```nix
null
```



*Example:*

```
builtins.outputOf plan.outPath "out"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.profilingDetail



The profiling detail level\. ` null ` leaves the default in place\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"toplevel-functions"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.setupBuildFlags



Extra flags passed to ` Setup build `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.setupHaddockFlags



Extra flags passed to ` Setup haddock `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.src



Replacement source for the package\.



*Type:*
null or absolute path or package



*Default:*

```nix
null
```



*Example:*

```
./vendored/my-dep
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## packages\.\<name>\.wasm-opt\.level



The ` -O ` level wasm-opt runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
null
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## _module\.args

Additional arguments passed to each module in addition to ones
like ` lib `, ` config `,
and ` pkgs `, ` modulesPath `\.

This option is also available to all submodules\. Submodules do not
inherit args from their parent module, nor do they provide args to
their parent module or sibling submodules\. The sole exception to
this is the argument ` name ` which is provided by
parent modules to a submodule and contains the attribute name
the submodule is bound to, or a unique generated name if it is
not bound to an attribute\.

Some arguments are already passed by default, of which the
following *cannot* be changed with this option:

 - ` lib `: The nixpkgs library\.

 - ` config `: The results of all options after merging the values from all modules together\.

 - ` options `: The options declared in all modules\.

 - ` specialArgs `: The ` specialArgs ` argument passed to ` evalModules `\.

 - All attributes of ` specialArgs `
   
   Whereas option values can generally depend on other option values
   thanks to laziness, this does not apply to ` imports `, which
   must be computed statically before anything else\.
   
   For this reason, callers of the module system can provide ` specialArgs `
   which are available during import resolution\.
   
   For NixOS, ` specialArgs ` includes
   ` modulesPath `, which allows you to import
   extra modules from the nixpkgs package tree without having to
   somehow make the module aware of the location of the
   ` nixpkgs ` or NixOS directories\.
   
   ```
   { modulesPath, ... }: {
     imports = [
       (modulesPath + "/profiles/minimal.nix")
     ];
   }
   ```

For NixOS, the default value for this option includes at least this argument:

 - ` pkgs `: The nixpkgs package set according to
   the ` nixpkgs.pkgs ` option\.



*Type:*
lazy attribute set of raw value



*Default:*

```nix
{ }
```

*Declared by:*
 - [\<nixpkgs/lib/modules\.nix>](https://github.com/NixOS/nixpkgs/blob//lib/modules.nix)



## cabalProject



Content of the ` cabal.project ` file\. ` null ` uses the file carried by
the source\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```
packages: .
tests: true
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## cabalProjectFileName



Name of the cabal project file\.



*Type:*
string



*Default:*

```nix
"cabal.project"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## cabalProjectLocal



Content of the ` cabal.project.local ` file\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"allow-newer: aeson:*"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## clean-src



Filter ` src ` through the ` .gitignore ` it carries before copying it
into the store\. Build artifacts (` dist-newstyle `, ` result `, ` .git `)
then do not become part of every derivation that names the project
source\. A rebuild then does not rehash them\. This applies only when
` src ` is a path\. A derivation is used as-is\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## clean-src-ignore-files



The ignore files read when ` clean-src ` is enabled\. Paths are
relative to the root of the source tree\.

Every pattern uses the root as its base, whichever file it came
from\. An anchored pattern in a nested file (` dist/* `) therefore
matches against the root, not against the file’s own directory\.
Where that matters, add the pattern to ` clean-src-patterns ` instead\.



*Type:*
list of string



*Default:*

```nix
[
  "/.gitignore"
]
```



*Example:*

```nix
[
  "/.gitignore"
  "/frontend/.gitignore"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## clean-src-patterns



Extra gitignore-syntax patterns, applied on top of the files
` clean-src-ignore-files ` names, when ` clean-src ` is enabled\. A bare
pattern (` dist-js `) matches at any depth\. An anchored pattern read
against the root cannot\.



*Type:*
strings concatenated with “\\n”



*Default:*

```nix
""
```



*Example:*

```nix
''
  dist-wasm
  dist-js
''
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.



*Type:*
list of absolute path



*Default:*

```nix
[ ]
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.



*Type:*
list of string



*Default:*

```nix
[
  "--language_in UNSTABLE"
  "--warning_level QUIET"
  "--isolation_mode IIFE"
  "--assume_function_wrapper"
  "--emit_use_strict"
  "--jscomp_off=undefinedVars"
]
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## closure-compiler\.level



The ` --compilation_level ` closure-compiler runs at\.



*Type:*
one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
"ADVANCED"
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## compiler



The GHC to build with:

 - ` name ` selects one of the driver’s own compilers
 - ` package ` supplies one from outside them, and the sibling fields
   are the attributes the drivers read off a compiler
 - ` platforms ` gives cross targets their own compiler and toolchain

A platform without an entry uses the fields above it\.

nix-haskell already has these settings for some compilers, under
` compilers `\. For example, ` compilers.ghc-wasm-meta.enable = true `
sets up the wasm GHC from ghc-wasm-meta\.



*Type:*
submodule



*Default:*

```nix
{ }
```



*Example:*

````nix
{
  name = "ghc912";

  # a bindist for the wasm target, with the toolchain it was built
  # with, as `compilers.ghc-wasm-meta` supplies it
  platforms.wasi32 = {
    package = wasm-ghc;
    version = "9.12.4.20260731";
    targetPrefix = "wasm32-wasi-";
    enableShared = true;
    haskell-nix.libDir = "lib";
    haskell-nix.extraNonReinstallablePkgs = [ "system-cxx-std-lib" ];
    nixpkgs.enableExternalInterpreter = false;
    toolchain = {
      package = wasi-sdk;
      cc = "wasm32-wasi-clang";
      ar = "llvm-ar";
      ld = "wasm-ld";
      strip = "llvm-strip";
    };
  };
}

````

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.enableShared



Whether the compiler can build shared libraries\. Each driver reads
it:

 - haskell\.nix sets every component’s ` shared: ` flag from it
 - nixpkgs builds a cross package set non-static, with shared
   libraries instead of static ones

GHC’s wasm backend needs it, because its Template Haskell
interpreter loads shared objects\.



*Type:*
null or boolean



*Default:*
` null `: the ` enableShared ` of ` package `, else ` true `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.package



A compiler used directly instead of one from the driver’s package
sets:

 - a bindist
 - an out-of-tree cross compiler
 - a locally built GHC

The sibling fields are spliced onto the package\. Both drivers
read them off the compiler itself, and a bindist generally
carries none of them\.



*Type:*
null or package



*Default:*

```nix
null
```



*Example:*

```
pkgs.haskell.compiler.ghc912
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.haskell-nix



Compiler details only the haskell\.nix driver reads\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.haskell-nix\.extraNonReinstallablePkgs



Packages to copy from the compiler’s database, with the
packages they need\. Name a package that only a plan package
needs, such as ` system-cxx-std-lib ` for a simdutf ` text `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "system-cxx-std-lib"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.haskell-nix\.libDir



The compiler’s library directory, relative to its store path,
where the driver looks for the package database and
` settings `\. A relocatable bindist keeps them directly under
` lib `, rather than under the ` lib/<prefix>ghc-<version>/lib `
of a version-named install\.



*Type:*
null or string



*Default:*
` null `: the ` libDir ` of ` package `, else the path haskell\.nix derives from the version



*Example:*

```nix
"lib"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.name



The compiler’s name in the driver’s package sets
(` haskell-nix.compiler.<name> `, ` pkgs.haskell.packages.<name> `),
and the name the driver pins the project’s packages under\. With
` package ` set, the name selects the set whose compiler the package
replaces\. Set it only when the driver does not know the name
derived from the version\.



*Type:*
null or string



*Default:*
` null `: the driver’s own compiler, ` ghc914 ` for haskell\.nix and
` ghc912 ` for nixpkgs, where no stackage snapshot covers 9\.14 yet



*Example:*

```nix
"ghc912"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.nixpkgs



Compiler details only the nixpkgs driver reads\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.nixpkgs\.enableExternalInterpreter



Whether to run Template Haskell splices through nixpkgs’
external interpreter, which proxies them to the target over
a socket\. Set ` false ` when:

 - the compiler runs splices itself, such as GHC’s wasm
   backend
 - the target has no sockets to proxy over



*Type:*
null or boolean



*Default:*
` null `: nixpkgs’ own choice, which is to use the external
interpreter whenever it is cross-compiling and an emulator
exists for the target

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.nixpkgs\.haskellCompilerName



The compiler’s cabal name\. The driver names the package
database directories of everything it builds after this
name, and passes the name to cabal2nix as ` --compiler `\.



*Type:*
null or string



*Default:*
` null `: the ` haskellCompilerName ` of ` package `, else ` ghc-<version> `



*Example:*

```nix
"ghc-9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms



Per-platform compilers, keyed by ` pkgsCross ` platform name
(the keys of ` shell.crossPlatforms ` and ` projectCross `)\. An
entry has the same fields as the compiler above\. A field an
entry leaves unset resolves from that entry’s own ` package `,
not from the compiler above\. A per-driver definition anywhere
under ` compiler.platforms ` replaces the whole table for that
driver\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```



*Example:*

```
{ wasi32 = { package = ghc-wasm-bindist; haskell-nix.libDir = "lib"; }; }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.enableShared



Whether the compiler can build shared libraries\. Each driver reads
it:

 - haskell\.nix sets every component’s ` shared: ` flag from it
 - nixpkgs builds a cross package set non-static, with shared
   libraries instead of static ones

GHC’s wasm backend needs it, because its Template Haskell
interpreter loads shared objects\.



*Type:*
null or boolean



*Default:*
` null `: the ` enableShared ` of ` package `, else ` true `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.package



A compiler used directly instead of one from the driver’s package
sets:

 - a bindist
 - an out-of-tree cross compiler
 - a locally built GHC

The sibling fields are spliced onto the package\. Both drivers
read them off the compiler itself, and a bindist generally
carries none of them\.



*Type:*
null or package



*Default:*

```nix
null
```



*Example:*

```
pkgs.haskell.compiler.ghc912
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.haskell-nix



Compiler details only the haskell\.nix driver reads\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.haskell-nix\.extraNonReinstallablePkgs



Packages to copy from the compiler’s database, with the
packages they need\. Name a package that only a plan package
needs, such as ` system-cxx-std-lib ` for a simdutf ` text `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "system-cxx-std-lib"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.haskell-nix\.libDir



The compiler’s library directory, relative to its store path,
where the driver looks for the package database and
` settings `\. A relocatable bindist keeps them directly under
` lib `, rather than under the ` lib/<prefix>ghc-<version>/lib `
of a version-named install\.



*Type:*
null or string



*Default:*
` null `: the ` libDir ` of ` package `, else the path haskell\.nix derives from the version



*Example:*

```nix
"lib"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.name



The compiler’s name in the driver’s package sets
(` haskell-nix.compiler.<name> `, ` pkgs.haskell.packages.<name> `),
and the name the driver pins the project’s packages under\. With
` package ` set, the name selects the set whose compiler the package
replaces\. Set it only when the driver does not know the name
derived from the version\.



*Type:*
null or string



*Default:*
` null `: the driver’s own compiler, ` ghc914 ` for haskell\.nix and
` ghc912 ` for nixpkgs, where no stackage snapshot covers 9\.14 yet



*Example:*

```nix
"ghc912"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.nixpkgs



Compiler details only the nixpkgs driver reads\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.nixpkgs\.enableExternalInterpreter



Whether to run Template Haskell splices through nixpkgs’
external interpreter, which proxies them to the target over
a socket\. Set ` false ` when:

 - the compiler runs splices itself, such as GHC’s wasm
   backend
 - the target has no sockets to proxy over



*Type:*
null or boolean



*Default:*
` null `: nixpkgs’ own choice, which is to use the external
interpreter whenever it is cross-compiling and an emulator
exists for the target

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.nixpkgs\.haskellCompilerName



The compiler’s cabal name\. The driver names the package
database directories of everything it builds after this
name, and passes the name to cabal2nix as ` --compiler `\.



*Type:*
null or string



*Default:*
` null `: the ` haskellCompilerName ` of ` package `, else ` ghc-<version> `



*Example:*

```nix
"ghc-9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.targetPrefix



The prefix on the compiler’s executables\. Both drivers invoke
every tool by its prefixed name\.



*Type:*
null or string



*Default:*
` null `: the ` targetPrefix ` of ` package `, else the empty string



*Example:*

```nix
"wasm32-wasi-"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain



The C toolchain the compiler was configured with, when that is not
the one the surrounding package set supplies\. The drivers point
everything built with the compiler back at it, since ` Setup configure `’s foreign-dependency checks otherwise look in the wrong
sysroot\. Each driver does that its own way:

 - haskell\.nix passes it as every package’s configure flags
 - nixpkgs makes it the cross package set’s toolchain outright



*Type:*
submodule



*Default:*

```nix
{ }
```



*Example:*

```
{ package = wasi-sdk; cc = "clang"; ar = "llvm-ar"; }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.package



The toolchain itself\. The nixpkgs driver also makes it a
setup dependency of every package, so that a setup hook
exporting ` CC `, ` AR ` and the other tool variables is
honored\.



*Type:*
null or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.ar



The archiver’s name in the toolchain’s ` bin `, passed to cabal as ` --with-ar `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"llvm-ar"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.cc



The C compiler’s name in the toolchain’s ` bin `, passed to cabal as ` --with-gcc `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"wasm32-wasi-clang"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.extra



Extra ` --with-<key> ` tools of the toolchain\. The key is
cabal’s name for the tool, the value its executable name in
the toolchain package’s ` bin `\. The driver emits them after
the fixed tools\. Cabal takes a flag’s last occurrence, so
an entry can also override one of them\.



*Type:*
attribute set of string



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  pkg-config = "wasm32-wasi-pkg-config";
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.ld



The linker’s name in the toolchain’s ` bin `, passed to cabal as ` --with-ld `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"wasm-ld"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.toolchain\.strip



The strip utility’s name in the toolchain’s ` bin `, passed to cabal as ` --with-strip `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"llvm-strip"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.platforms\.\<name>\.version



The compiler’s version\. Both drivers read it off the compiler, for
paths and for ` impl(ghc >= ...) ` conditionals\.

Some builds cannot use the compiler package itself:

 - the nixpkgs package set the driver builds the project against
 - haskell\.nix’s shell tools

These builds use the driver’s stock compiler of the same
major\.minor\.patch instead\.

Set this for a nightly bindist\. A nightly’s name carries only its
series\.



*Type:*
null or string



*Default:*
` null `: the ` version ` of ` package `, else the version in its name



*Example:*

```nix
"9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.targetPrefix



The prefix on the compiler’s executables\. Both drivers invoke
every tool by its prefixed name\.



*Type:*
null or string



*Default:*
` null `: the ` targetPrefix ` of ` package `, else the empty string



*Example:*

```nix
"wasm32-wasi-"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain



The C toolchain the compiler was configured with, when that is not
the one the surrounding package set supplies\. The drivers point
everything built with the compiler back at it, since ` Setup configure `’s foreign-dependency checks otherwise look in the wrong
sysroot\. Each driver does that its own way:

 - haskell\.nix passes it as every package’s configure flags
 - nixpkgs makes it the cross package set’s toolchain outright



*Type:*
submodule



*Default:*

```nix
{ }
```



*Example:*

```
{ package = wasi-sdk; cc = "clang"; ar = "llvm-ar"; }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.package



The toolchain itself\. The nixpkgs driver also makes it a
setup dependency of every package, so that a setup hook
exporting ` CC `, ` AR ` and the other tool variables is
honored\.



*Type:*
null or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.ar



The archiver’s name in the toolchain’s ` bin `, passed to cabal as ` --with-ar `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"llvm-ar"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.cc



The C compiler’s name in the toolchain’s ` bin `, passed to cabal as ` --with-gcc `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"wasm32-wasi-clang"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.extra



Extra ` --with-<key> ` tools of the toolchain\. The key is
cabal’s name for the tool, the value its executable name in
the toolchain package’s ` bin `\. The driver emits them after
the fixed tools\. Cabal takes a flag’s last occurrence, so
an entry can also override one of them\.



*Type:*
attribute set of string



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  pkg-config = "wasm32-wasi-pkg-config";
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.ld



The linker’s name in the toolchain’s ` bin `, passed to cabal as ` --with-ld `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"wasm-ld"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.toolchain\.strip



The strip utility’s name in the toolchain’s ` bin `, passed to cabal as ` --with-strip `\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"llvm-strip"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compiler\.version



The compiler’s version\. Both drivers read it off the compiler, for
paths and for ` impl(ghc >= ...) ` conditionals\.

Some builds cannot use the compiler package itself:

 - the nixpkgs package set the driver builds the project against
 - haskell\.nix’s shell tools

These builds use the driver’s stock compiler of the same
major\.minor\.patch instead\.

Set this for a nightly bindist\. A nightly’s name carries only its
series\.



*Type:*
null or string



*Default:*
` null `: the ` version ` of ` package `, else the version in its name



*Example:*

```nix
"9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## compilers\.ghc-wasm-meta\.enable



Whether to enable ghc-wasm-meta’s wasm GHC\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/compilers/ghc-wasm-meta](file://<nix-haskell>/modules/compilers/ghc-wasm-meta)



## compilers\.ghc-wasm-meta\.flavour



The GHC series to take from the pin\.



*Type:*
string



*Example:*

```nix
"9.12"
```

*Declared by:*
 - [<nix-haskell>/modules/compilers/ghc-wasm-meta](file://<nix-haskell>/modules/compilers/ghc-wasm-meta)



## compilers\.ghc-wasm-meta\.version



The full version of a nightly bindist\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/compilers/ghc-wasm-meta](file://<nix-haskell>/modules/compilers/ghc-wasm-meta)



## content-addressed



Which packages to build content-addressed, which needs Nix’s
` ca-derivations `:

 - ` "off" `: none
 - ` "local" `: the project’s local packages
 - ` "all" `: the local packages and every package they depend on

` packages.<name>.contentAddressed ` decides for one package\.



*Type:*
one of “off”, “local”, “all”



*Default:*

```
config.fine-grained.enable
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## cross-wrappers



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The wrapper scripts a shell gets for one cross compiler\. Each is
a ` <target-prefix> ` dispatcher that runs the compiler’s tools with
the native link flags filtered away\. The call carries:

 - ` ghc `, the cross compiler
 - ` pkgs `, what the scripts are built with

The default returns no script for a compiler without a target
prefix\.



*Type:*
function that evaluates to a(n) list of package



*Default:*

```
<nix-haskell>/libs/cross/wrappers.nix
```



*Example:*

```
{ ghc, pkgs }: []
```

*Declared by:*
 - [<nix-haskell>/modules/cross](file://<nix-haskell>/modules/cross)



## extraCabalProject



Lines to append to ` cabal.project `\.



*Type:*
list of strings concatenated with “\\n”



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "allow-newer: aeson:*"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained



Experimental: builds the selected packages one module at a time, so
that a change to one module rebuilds one module\. Evaluation reads
` builtins.outputOf `, and the builds need Nix 2\.36 or later with
` ca-derivations ` and ` dynamic-derivations ` on, or the Nix of ` nix `
below\.

The modules hold the ways of one ` Setup build `, so a package that
keeps ` packages.<name>.enableLibraryProfiling ` on compiles every
module a second time\. The drivers warn when that happens\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.enable



Which packages to build module by module:

 - ` "off" `: none, so the drivers keep their own build paths
 - ` "local" `: the project’s local packages
 - ` "all" `: the local packages and every package they depend on

` packages.<name>.fine-grained.enable ` decides for one package\.
Cross platforms are never built this way\.



*Type:*
one of “off”, “local”, “all”



*Default:*

```nix
"off"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.configure-flags



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The configure flags of one package’s plan, one step per
driver\. The nixpkgs call carries ` name `, ` tweaks `,
` ghc-options `, ` ghc ` and ` pkgs `\. The haskell\.nix call carries
` name `, ` component `, ` ghc ` and ` pkgs `\.

The flags must make configure compute the ghc flags that the
package’s own configure computes\. A mismatch costs
recompilation\. Replace this step where something the default
cannot read changes a build way, such as the nixpkgs driver’s
` package-arguments ` or ` overrides `\.



*Type:*
function that evaluates to a(n) string



*Default:*

```
<nix-haskell>/libs/nixpkgs/fine-grained/configure-flags.nix
<nix-haskell>/libs/haskell-nix/fine-grained/configure-flags.nix
```



*Example:*

```
args: import "${nix-haskell-libs}/nixpkgs/fine-grained/configure-flags.nix" { inherit lib; } args
  + " --ghc-option=-fno-ignore-asserts"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.ghc-shim



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The compiler that a plan’s configure records, so that
sandstone reads the flags Cabal computed\. The call carries
` pkgs ` and ` ghc `, and each driver passes its own compiler\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/fine-grained/ghc-shim.nix
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.intermediates



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Builds one package’s plan, the derivation whose output is the
derivation that assembles that package’s modules\. One step
per driver\. The nixpkgs call carries ` name `, ` package `,
` dependencies `, ` ghc `, ` shim `, ` tool `, ` configure-flags ` and
` pkgs `\. The haskell\.nix call carries ` name `, ` version `,
` src `, ` subdir `, ` setup `, ` config-files `, ` build-flags `,
` ghc `, ` shim `, ` tool `, ` configure-flags ` and ` pkgs `\.



*Type:*
function that evaluates to a(n) raw value



*Default:*

```
<nix-haskell>/libs/nixpkgs/fine-grained/intermediates.nix
<nix-haskell>/libs/haskell-nix/fine-grained/intermediates.nix
```



*Example:*

```
args: import "${nix-haskell-libs}/nixpkgs/fine-grained/intermediates.nix" { inherit lib; }
  (args // { configure-flags = args.configure-flags + " --enable-tests"; })
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.nix



A Nix with dynamic derivations and the ` builder-rpc-v0 `
system feature, the one sandstone pins\. Build it and run it
as the daemon, or drive a store of its own with it\. A daemon
on Nix 2\.36 or later with the features on needs neither\.



*Type:*
package



*Default:*

```
<sandstone>.nix
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.run



` bin/fine-grained-nix `: the Nix of ` nix ` above, driving a
store of its own with the features on, for a machine whose
daemon carries none of them\. The machine’s store fills that
one by copy\. ` NIX_DYNAMIC_DRV_STORE ` names the store, and
unset it is ` .nix/store ` under the nearest project root\.



*Type:*
package



*Default:*

```
<nix-haskell>/libs/fine-grained/run.nix
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.sandstone



The sandstone checkout, read with the nixpkgs and the Nix
overlay that it pins itself\. Those are not a driver’s, and
these builds use only the tool that it carries\.



*Type:*
raw value



*Default:*

```
import config.inputs.sandstone {
  nixpkgsArgs = {
    localSystem = {
      system = config.system;
    };
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## fine-grained\.tool



The package that carries ` bin/cabal-dyn-drv `, which builds
every plan\.



*Type:*
package



*Default:*

```
<sandstone>.haskellPackages.sandstone
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## ghcOptions



GHC flags applied project-wide\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-O2"
  "-fexpose-all-unfoldings"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## hackage-overlays



Packages to make visible to dependency resolution without being
published to Hackage\. One example is obelisk-generated-static\.



*Type:*
list of (attribute set)



*Default:*

```nix
[ ]
```



*Example:*

```
[
  {
    name = "android-activity";
    version = "0.1.1";
    src = pkgs.fetchFromGitHub {
      owner = "obsidiansystems";
      repo = "android-activity";
      rev = "2bc40f6f907b27c66428284ee435b86cad38cff8";
      sha256 = "sha256-AIpbe0JZX68lsQB9mpvR7xAIct/vwQAARVHAK0iChV4=";
    };
  }
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## haskell-nix\.compiler-version



The version of the compiler this driver builds with\. Both drivers
answer to the same name, and each answers for itself\. They mirror
` compiler ` separately and fall back to different compilers of
their own\. A project that wants to know what it builds against
asks the driver:

```
config.<driver>.compiler-version
```



*Type:*
string



*Default:*
the version ` compiler.version ` states, or the one carried by the
compiler the driver resolves: the package a project brought, or the
one haskell\.nix has under that name

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.cross-compiler



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The compiler this driver builds a cross target with, by
` pkgs.pkgsCross ` name\. Both drivers answer to the same name\. A
step that needs the compiler an artifact was built with, as
` wasm-jsffi ` does, asks the same way whichever driver built the
artifact:

```
config.<driver>.cross-compiler "wasi32"
```



*Type:*
function that evaluates to a(n) package



*Default:*

```
platform:
  config."haskell-nix".project.projectCross.<platform>.pkg-set.config.ghc.package
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.cross-exe



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

What this driver builds an executable into, for one cross target\.
Both drivers answer to the same name\. The answer carries the
executable at ` bin/<exe> `\. A wasm target’s binary sits at
` bin/<exe>.wasm `, and a javascript target’s linked directory at
` bin/<exe>.jsexe `\. ` bundles ` optimizes this result\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
{ platform, package, exe }:
  config."haskell-nix".project.projectCross.<platform>
    .hsPkgs.<package>.components.exes.<exe>
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.default-compiler



The ` compiler.name ` this driver falls back to when no
` compiler.package ` is set\. A project’s own ` compiler.name `
overrides it\.



*Type:*
string



*Default:*

```nix
"ghc914"
```



*Example:*

```nix
"ghc910"
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.extraSrcFiles



Files from the project source to add to component builds, in
haskell\.nix’s ` extraSrcFiles ` shape: ` library.extraSrcFiles `,
` exes.<name>.extraSrcFiles `, and so on\.



*Type:*
attribute set



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  library = {
    extraSrcFiles = [
      "static/style.css"
    ];
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.haskell-nix



What the overlay adds to that package set: the compilers, the hackage
index, and the ` project ` function the driver calls with
` haskell-nix.options `\.



*Type:*
raw value



*Default:*

```
config."haskell-nix".nixpkgs.haskell-nix
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.input



The haskell\.nix checkout this driver builds with, imported for
` system `\. The driver takes everything else out of it: the nixpkgs
it pins, the overlay that builds a project, and the helpers for
selecting components\.



*Type:*
raw value



*Default:*

```
import config.inputs."haskell-nix" { inherit system; }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.lib



haskell\.nix’s own helpers, ` haskellLib `: selecting a project’s local
packages, collecting components and checks, and the compiler
plumbing a bespoke compiler needs\.



*Type:*
raw value



*Default:*

```
config."haskell-nix".haskell-nix.haskellLib
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.nixpkgs



The package set the driver builds with, and the one every native
tool in its shell comes from\.



*Type:*
raw value



*Default:*

```
import config."haskell-nix".nixpkgsSource ({ inherit system; } // config."haskell-nix".nixpkgsArgs)
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.nixpkgsArgs



The arguments the driver imports nixpkgs with: haskell\.nix’s own
overlays, which put ` haskell-nix ` into the package set, then the
overlays of ` inputs.pkgs `, and the configuration its compilers are
built under\.



*Type:*
raw value



*Default:*

```
config."haskell-nix".input.nixpkgsArgs // {
  overlays = config."haskell-nix".input.nixpkgsArgs.overlays ++ config.inputs.pkgs.overlays;
}
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.nixpkgsSource



The nixpkgs this driver builds from: the one haskell\.nix pins, not
the project’s ` inputs.nixpkgs `\. haskell\.nix’s overlays and its
compilers are written against that revision\. The nixpkgs driver
follows the project’s pin instead\.



*Type:*
raw value



*Default:*

```
config."haskell-nix".input.sources.nixpkgs-unstable
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options



haskell\.nix project options, passed to haskell\.nix’s ` project `
function as given\. Any option of haskell\.nix’s own project modules
can be set here (` index-state `, ` cabalProjectFreeze `,
` extra-hackages `, ` pkg-def-extras `, ` shell.exactDeps `, …)\. The
driver fills many of them from the common options through its
` translation ` table\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.builderVersion



Selects which component builder is used for per-component derivations\.

 - ` 1 ` (default) — the Setup\.hs-based builder (comp-builder\.nix)\.
 - ` 2 ` — the cabal v2-build-based slicing builder
   (comp-v2-builder\.nix)\.
   This is project-wide\.  Set it on the project module to switch
   builders; there is no per-component opt-in\.



*Type:*
signed integer



*Default:*

```nix
1
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.cabalProject



The contents of the ` cabal.project ` file\.  ` null ` (when there is no
project file) plans the packages in the root of ` src `\.



*Type:*
null or strings concatenated with “\\n”



*Default:*
the contents of ` cabalProjectFileName ` in ` evalSrc `, if there is one

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.cabalProjectFileName



The name of the project file in ` src ` that ` cabalProject ` is read
from\.



*Type:*
string



*Default:*

```nix
"cabal.project"
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.cabalProjectFreeze



Text added to the project as ` cabal.project.freeze `\.  A
` cabal.project.freeze ` file in ` src ` is not read; use
` builtins.readFile ./cabal.project.freeze ` for that\.



*Type:*
strings concatenated with “\\n”



*Default:*

```nix
""
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.cabalProjectLocal



Text appended to the ` cabalProject ` text, for settings that would
otherwise go in a ` cabal.project.local `\.  (It is not a separate
` cabal.project.local `, so ` cabalProjectFreeze ` constraints, which
are in a ` cabal.project.freeze `, come after it\.)  A
` cabal.project.local ` file in ` src ` is not read; use
` builtins.readFile ./cabal.project.local ` for that\.



*Type:*
strings concatenated with “\\n”



*Default:*

```nix
""
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.checkMaterialization



If true the nix files will be generated used to check plan-sha256 and material



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.compiler-nix-name



The name of the ghc compiler to use eg\. “ghc884”



*Type:*
string

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.compilerSelection



Use GHC from pkgs\.haskell instead of pkgs\.haskell-nix



*Type:*
unspecified value



*Default:*
` p.haskell-nix.compiler `, with each compiler set up to run ` evalSystem ` tools

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.configureArgs



Extra arguments to pass to ` cabal v2-configure `\.
` --enable-tests --enable-benchmarks ` are included by default\.
If the tests and benchmarks are not needed and they
cause the wrong plan to be chosen, then we can use
` configureArgs = "--disable-tests --disable-benchmarks"; `



*Type:*
null or strings concatenated with " "



*Default:*

```nix
""
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.crossPlatforms



The cross-compilation platforms of the project, selected from
` pkgs.pkgsCross `-like platforms (see ` lib.systems.examples ` in
nixpkgs)\.  The default for ` shell.crossPlatforms ` and
` flake.crossPlatforms `\.



*Type:*
unspecified value



*Default:*

```nix
p: [ ]
```



*Example:*

```nix
p: [ p.ghcjs p.mingwW64 ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.evalPackages



Packages used to run ` cabal ` and ` nix-tools `, derived from
` evalSystem ` via the memoised ` haskell-nix.evalPackages ` attrset\.
Defaults to ` pkgs.pkgsBuildBuild ` when ` evalSystem ` matches the
` pkgsBuildBuild ` system (the common case), otherwise a shared
nixpkgs imported for ` evalSystem ` from the same path and overlays\.
Select the eval platform with ` evalSystem ` rather than setting this
directly; setting it is deprecated and gives a warning\.



*Type:*
attribute set



*Default:*

```nix
pkgs.haskell-nix.evalPackages.${config.evalSystem}
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.evalSrc



Allows a different version of the src to be used at eval time\.
This is useful when building the source may require a build machine\.
To avoid an eval time dependency on a build machine set ` evalSrc `
to either:

 - A version of the source built using ` evalPackages `
 - A version of the source that does not require building



*Type:*
absolute path or package



*Default:*

```nix
config.src
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.evalSystem



Specifies the system on which ` cabal ` and ` nix-tools ` should run\.
If not specified the ` pkgsBuildBuild ` system will be used\.
If there are no builders for the ` pkgsBuildBuild ` system
specifying a system for which there are builders will
allow the evaluation of the haskell project to work\.



*Type:*
string



*Default:*
the system of ` pkgs.pkgsBuildBuild ` (or of ` evalPackages `, when that is set)

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.extra-hackage-tarballs



The ` 01-index.tar.gz ` index of each extra Hackage repository the
` cabal.project ` uses, by repository name\.  Use with
` extra-hackages `\.



*Type:*
null or (attribute set)



*Default:*

```nix
{ }
```



*Example:*

```nix
{ my-hackage = ./01-index.tar.gz; }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.extra-hackages



The Nix expressions (as generated by ` hackage-to-nix `) of Hackage
repositories the project uses besides the main one\.  See also
` extra-hackage-tarballs `\.



*Type:*
null or (list of unspecified value)



*Default:*

```nix
[ ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.flake



Default arguments to use for the ` p.flake `\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.flake\.packages

The packages the flake outputs are made for: a function from the
project’s package set to an attribute set of packages\.  By default,
the project’s own packages\.



*Type:*
unspecified value



*Default:*

```nix
haskellLib.selectProjectPackages
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.ciSkip



Component ids (` pkg:lib:sublib `) to leave out of the flake ` ciJobs `
and ` hydraJobs ` (they stay in ` packages `)\.  By default (` null `)
these are the sub-libraries that only components which are not
built use, such as a private library used only by test suites
when the plan disables them (` configureArgs = "--disable-tests" `),
see ` haskellLib.subLibrariesOnlyForUnbuilt `\.  Set it to ` [] ` to
build them all\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.coverageProjectModule



Project module for use when generating coverage reports\.  The
coverage jobs turn coverage on for the project packages:

 - ` builderVersion = 1 `: they set ` packages.X.doCoverage `\.  To
   leave a package out, give it a plain definition here
   (` modules = [{ packages.X.doCoverage = false; }] `); a
   ` lib.mkDefault false ` is not enough\.
 - ` builderVersion = 2 `: ` doCoverage ` alone is ignored (coverage
   has to be in the plan), so they add
   ` package X ` / ` coverage: True ` to ` cabalProjectLocal `\.  To leave a
   package out, add ` package X ` / ` coverage: False ` to
   ` cabalProjectLocal ` here (it comes after theirs, so it wins)\.
   Setting ` packages.X.doCoverage = false ` conflicts with the
   plan’s ` true `\.

Whether a project is v2 is read from the project with this module
applied, so a module that sets ` builderVersion ` is honoured\.



*Type:*
unspecified value



*Default:*

```nix
{ }
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.crossPlatforms



Cross-compilation platforms to add flake outputs for\.  Their names
get the platform as a prefix, for instance
` nix build .#javascript-unknown-ghcjs:hello:exe:hello `\.



*Type:*
unspecified value



*Default:*
the project’s ` crossPlatforms `



*Example:*

```nix
p: [ p.ghcjs ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.doCoverage



Specifies if the flake ` ciJobs ` and ` hydraJobs ` should include code
coverage reports\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.doDefaults



Specifies if the flake should have ` packages.default ` and
` apps.default ` (for a bare ` nix build ` and ` nix run `) when there is
a package in the project directory: its executable if it has
exactly one, and otherwise its library\.  Only the flake without a
cross or variant prefix gets them\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.doHaddock



Specifies if the flake ` ciJobs ` and ` hydraJobs ` should include a
` haddock ` group building the documentation (` .doc `) of each
library/test component that has haddock enabled, so that broken
documentation is caught by CI (see \#1932)\.  Packages with an empty
library (no exposed modules) fail with “haddock: No input file(s)”;
set ` packages.<name>.doHaddock = false ` for those\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.flake\.variants



This allows flakes to easily include variations of the
project by with different project arguments\.
Anything you can pass to ` project.addModule ` can be used\.
For instance to include variants using ghc 9\.2\.6:

```
  flake.variants.ghc928.compiler-nix-name = pkgs.lib.mkForce "ghc928";
```

Then use it with:

```
  nix build .#ghc928:hello:exe:hello
```



*Type:*
attribute set of unspecified value



*Default:*

```nix
{ }
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/flake\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/flake.nix)



## haskell-nix\.options\.ghc



Deprecated in favour of ` compiler-nix-name `



*Type:*
null or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.ghcOverride



Used when we need to set ghc explicitly during bootstrapping



*Type:*
null or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.hpack



The ` hpack ` that turns ` package.yaml ` files into ` .cabal ` files, for
the packages of a cabal project (` supportHpack = true `) that have no
` .cabal ` file\.  When it is set, it runs on the project source (the
whole source, as the source filter leaves it) in a step of its own,
and the ` .cabal ` files it writes are what ` plan-to-nix ` reads and
what the packages are built with (the builders do not run hpack
again), so the plan and the build always agree\.  Editing a source
file re-runs only that hpack step; the project is only planned again
when a generated ` .cabal ` file changes\.

A version string (pin it, e\.g\. ` "0.38.1" `), or other
` haskell-nix.tool ` arguments (an attribute set, a module list or a
function), builds that hpack with ` haskell-nix.tool ` and the
project’s compiler, on ` evalSystem ` (so each compiler builds its
own hpack before the project can be planned)\.  A derivation with
` bin/hpack ` is used as it is; it must run on ` evalSystem `\.  ` null `
(the default) uses the hpack that ships with nix-tools, which the
builders also run\.

Stack projects ignore it (with a warning): ` stack-to-nix ` plans with
its own built-in hpack\.



*Type:*
null or package or string or (attribute set) or list of unspecified value or function that evaluates to a(n) unspecified value



*Default:*

```nix
null
```



*Example:*

```nix
"0.38.1"
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.ignorePackageYaml



If set, prevents nix-tools from attempting to load package\.yaml even if it is present\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.index-sha256



The hash of the truncated hackage index-state



*Type:*
null or string



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.index-state



Hackage index-state, eg\. “2019-10-10T00:00:00Z”



*Type:*
null or string



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.injectStableHaskellBootPackages



Inject the stable-haskell GHC’s boot package sources
(source-repository-package on the configured GHC tree, exact
version pins for the hackage-resolved boot deps, and the
stage3-style project configuration) into the project’s
cabal\.project, so cabal plans and builds rts, base, … from
source alongside the project’s own packages\.

` null ` (the default) auto-detects: the injection is applied
exactly when the selected compiler is a stable-haskell
` -target ` cross wrapper (` passthru.emptyGlobalPackageDb `),
whose global package db ships no boot libraries\.  See
` modules/cabal-project.nix ` for the wiring\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.inputMap



Specifies the contents of urls in the cabal\.project file\.
The ` .rev ` attribute is checked against the ` tag ` for ` source-repository-packages `\.
For ` revision ` blocks the ` inputMap.<url> ` will be used and
they ` .tar.gz ` for the ` packages ` used will also be looked up
in the ` inputMap `\.



*Type:*
null or (attribute set)



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.materialized



Location of a materialized copy of the nix files



*Type:*
null or absolute path or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.modules



Modules for the project’s package set, for instance to set the
options of its packages and components (see
[Module options](modules\.md))\.



*Type:*
null or (list of unspecified value)



*Default:*

```nix
[ ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.name



Optional name for better error messages



*Type:*
null or string



*Default:*

```nix
"haskell-project"
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.nix-tools



nix-tools to use when converting the ` plan.json ` to nix



*Type:*
null or package



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.pkg-def-extras



Extra packages to add to the package set (` pkg-def `)\.



*Type:*
null or (list of unspecified value)



*Default:*

```nix
[ ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.plan-sha256



The hash of the plan-to-nix output (makes the plan-to-nix step a fixed output derivation)



*Type:*
null or string



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.prebuilt-depends



pre-built (perhaps proprietary) Haskell packages to make available as dependencies

See Note \[prebuilt dependencies] for more details



*Type:*
list of package



*Default:*

```nix
[ ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.prepopulateHackageIndex



Whether to prepopulate the full Hackage index (~1\.2 GB, truncated to the
project’s ` index-state `) into the ` CABAL_DIR ` used for plan-to-nix\.

cabal parses this index at startup on every invocation — even with
` active-repositories: :none ` — so for projects that resolve nothing from
Hackage (every dependency pinned as a local package or
source-repository-package, e\.g\. via ` replace-hackage-tarball-urls `), the
full index is a large, needless cost (seconds natively, minutes under
emulation)\.  Set this false for such projects to prepopulate an empty
index instead, which cabal loads instantly\.  Leave true (the default)
for normal projects that resolve dependencies from Hackage\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.projectFileName



Only for ` project' `: the project file in ` src ` to use, which makes
it a Stack project when it ends in ` .yaml ` and a cabal project
otherwise (with this file as ` cabalProjectFileName `)\.  By default
` project' ` uses ` cabal.project ` when ` src ` has one, and otherwise
` stack.yaml ` when it has that\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"stack.yaml"
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.sha256map



An alternative to adding ` --sha256 ` comments into the
cabal\.project file:
sha256map =
{ “https://github\.com/jgm/pandoc-citeproc”\.“0\.17”
= “0dxx8cp2xndpw3jwiawch2dkrkp15mil7pyx7dvd810pwc22pm2q”; };



*Type:*
null or (attribute set of (string or attribute set of string))



*Default:*

```nix
{
  "https://github.com/pepeiborra/ekg-json" = {
    "7a0af7a8fd38045fd15fb13445bdcc7085325460" = "sha256-fVwKxGgM0S4Kv/4egVAAiAjV7QB5PBqMVMCfsv7otIQ=";
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.shell



Arguments to use for the default shell ` p.shell ` (these are passed to p\.shellFor)\.
For instance to include ` cabal ` and ` ghcjs ` support use
shell = { tools\.cabal = {}; crossPlatforms = p: \[ p\.ghcjs ]; }



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.shell\.enableDWARF



Include debug info\.  Not used with ` builderVersion = 2 `\.



*Type:*
unspecified value



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.packageSetupDeps



Set to ` false ` to leave out custom-setup dependencies\.  Not used with ` builderVersion = 2 `\.



*Type:*
unspecified value



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.packages



The packages being worked on: a function from the project’s
package set to a list of packages\.  The shell provides their
dependencies, but not the packages themselves\.



*Type:*
unspecified value



*Default:*

```nix
ps: builtins.attrValues (haskellLib.selectLocalPackages ps)
```



*Example:*

```nix
ps: [ ps.my-lib ps.my-exe ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.additional



Like ` packages `, but the selected packages themselves are built and
included in the shell’s package db (not just their dependencies)\.  Not used with ` builderVersion = 2 `\.



*Type:*
unspecified value



*Default:*

```nix
_: [ ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.allToolDeps



Indicates if the shell should include all the tool dependencies
of the haskell packages in the project\.  Defaulted to ` false ` in
stack projects (to avoid trying to build the tools used by
every ` stackage ` package)\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.buildInputs



Passed to ` mkDerivation ` (via ` mkShell `)\.



*Type:*
list of unspecified value



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.components



Like ` packages `, but selects components\.  By default, all the
components of the selected packages\.  Not used with ` builderVersion = 2 `\.



*Type:*
unspecified value



*Default:*

```nix
ps: lib.concatMap haskellLib.getAllComponents (config.packages ps)
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.crossPlatforms



Cross-compilation platforms to add to the shell (their GHC and
cabal wrappers, such as ` javascript-unknown-ghcjs-cabal `)\.



*Type:*
unspecified value



*Default:*
the project’s ` crossPlatforms `



*Example:*

```nix
p: [ p.ghcjs p.mingwW64 ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.exactDeps



Stop the cabal solver from choosing any dependency that is not in
the package set\.  This sets ` CABAL_CONFIG `, which also turns off the
remote package servers\.  Not used with ` builderVersion = 2 `\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.exposePackagesVia



How the v2 shell’s pre-built library deps are made visible to
tools the user runs\.  One of:

 - “cabal-store” (default) — the composed store is linked
   into the cabal store (` cabal path --store-dir `) via a shellHook
   (or the explicit ` haskell-nix-cabal-store-sync ` command)\.
   ` cabal v2-build ` then reuses the units directly\.  The
   shell’s ` ghc ` is left plain, so ` runghc `/` ghci ` will not
   see the deps\.
 - “ghc-pkg” — the shell’s ` ghc ` is wrapped with
   GHC_ENVIRONMENT pointing at the composed store’s
   package\.db, so ` ghc `/` ghci `/` runghc `/` ghc-pkg ` see every
   dep directly\.  No files are written outside the shell\.
   Only affects ` shellFor ` under ` builderVersion = 2 `\.



*Type:*
one of “cabal-store”, “ghc-pkg”



*Default:*

```nix
"cabal-store"
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.includeExtraPackages



Include the libraries of the project’s ` extra-packages ` in the
shell’s package db, as if they were listed in ` additional `\.  They are
in the plan, but nothing in the project depends on them, so ` cabal build ` does not build them\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.inputsFrom



Other shells whose ` buildInputs ` and ` nativeBuildInputs ` are
included (see ` mkShell `)\.



*Type:*
list of unspecified value



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.name



The name of the shell derivation\.



*Type:*
null or string



*Default:*

```nix
null
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.nativeBuildInputs



Passed to ` mkDerivation ` (via ` mkShell `)\.  Non-Haskell tools for the
shell go here\.



*Type:*
list of unspecified value



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.passthru



Passed to ` mkDerivation ` (via ` mkShell `)\.



*Type:*
attribute set of unspecified value



*Default:*

```nix
{ }
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.shellHook



Bash statements that are run when the shell starts\.



*Type:*
string



*Default:*
sets ` EM_CACHE ` for ghcjs shells; otherwise empty

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.tools



Tools to put on ` PATH `, by name\.  A tool is a version, the arguments
of [` haskell-nix.tool `](tools\.md) (an attribute set, for instance
with ` version `, ` index-state ` or ` materialized `), or a derivation
used as it is\.  See [Tools](tools\.md), including how a tool given
in more than one place is merged\.



*Type:*
attribute set of (tool version, module spec or derivation)



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  cabal = "latest";
  hlint = "3.8";
  haskell-language-server = { version = "latest"; index-state = "2025-01-10T00:00:00Z"; };
}

```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.withHaddock



Include the documentation of the shell’s packages\.  Has no effect
with ` builderVersion = 2 `\.



*Type:*
boolean



*Default:*

```nix
config.withHoogle
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.shell\.withHoogle



Build a Hoogle index of the shell’s packages and provide the
` hoogle ` command\.  With ` builderVersion = 2 ` it only provides
` hoogle ` (run ` hoogle generate ` for an index)\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/haskell\.nix/modules/shell\.nix>](https://github.com/NixOS/nixpkgs/blob//haskell.nix/modules/shell.nix)



## haskell-nix\.options\.silenceOrgMoveWarning



Hide the warning shown when the project’s flake\.lock, niv or npins
pins still reference haskell\.nix (or hackage\.nix / stackage\.nix)
under its old GitHub owner\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.source-repo-override



Changes to the ` source-repository-package `s of the ` cabal.project `:
a function, by repository url, from the stanza’s data to its
replacement\.  Useful because cabal does not let a
` cabal.project.local ` replace a ` source-repository-package ` (for
instance to test against the latest version of a dependency)\.



*Type:*
attribute set of function that evaluates to a(n) (attribute set)



*Default:*

```nix
{ }
```



*Example:*

```nix
{ "https://github.com/input-output-hk/plutus-apps" =
    orig: orig // { subdirs = (orig.subdirs or [ "." ]) ++ [ "foo" ]; }; }

```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.src



The project’s source: the directory with the ` cabal.project ` (or
` stack.yaml `) file and the packages\.  Often filtered, for instance
with ` haskellLib.cleanGit ` or ` haskellLib.cleanSourceWith `\.



*Type:*
absolute path or package

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.supportHpack



Run hpack on the ` package.yaml ` of packages that have no ` .cabal `
file (see ` hpack `)\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.useLocalGhcLib



Expose the GHC compiler tree (configured-src + generated, the
` compiler/ ` subdir thereof) to the planner as a regular
reinstallable package source\.  Use this when the project
depends on / constrains the ` ghc ` package — e\.g\.
` ghc-lib-reinstallable `\.

The project-level wiring differs by builder:

 - Cabal projects (see ` modules/cabal-project.nix `) inject a
   ` source-repository-package ` block into ` cabalProjectLocal `
   so cabal hashes the wrapped repo’s content into
   ` pkg-src-sha256 `\.  Both plan-to-nix and the v2 slice see
   the same repo, so UnitIds align\.
 - Stack projects (see ` modules/stack-project.nix `) re-add
   the post-plan ` packages.ghc.src ` override that
   ` modules/configuration-nix.nix ` used to apply
   unconditionally — stack only supports the v1 builder for
   now, so the post-plan override is harmless (v1 doesn’t
   enforce UnitId alignment)\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.usePatchedHsc2hs



Offer cabal’s solver haskell\.nix’s patched hsc2hs as
` hsc2hs-${pkgs.haskell-nix.hsc2hs-patched-version} `, from a small
package repository added to the project (` haskell-nix-hsc2hs `)\.
It is stable-haskell’s batch cross-compilation fork of hsc2hs with
haskell\.nix’s fix to it (see overlays/hsc2hs\.nix), which makes
cross-compiled ` .hsc ` files much faster to process – around 15x
for the GHC JavaScript backend and 20x for wasm\.

It is only a candidate\.  It is chosen when a plan needs hsc2hs as a
build tool (` build-tool-depends ` or the legacy ` build-tools `) and
the version satisfies the constraints on it; otherwise cabal picks
another version as usual\.  Packages that do not ask for hsc2hs keep
using the compiler’s\.

A project that sets ` active-repositories ` has to list
` haskell-nix-hsc2hs ` itself for the repository to be used\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.v2LocalPackageSliceNames



Package names whose LIBRARY slices are built in cabal ` packages: `
mode, as ` v2LocalPackageSlices ` does for every local unit, but
without that option’s other project-wide effects (the solver’s
view of the compiler’s global db)\.  Set by the stable-haskell
boot injection for ` ghc `, whose unit id GHC itself hard-codes\.
Only meaningful with ` builderVersion = 2 `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.v2LocalPackageSlices



Build v2 slices for ` style: "local" ` plan units in cabal
` packages: ` mode instead of ` extra-packages: ` mode, so each
slice’s cabal elaborates — and REGISTERS — the same
deterministic local unit id the project plan records
(` base-4.22.0.0 `, ` rts-1.0.3-threaded-nodebug `, …), and the
slice/plan unit-id equality check is enforced for them\.

Set by the stable-haskell stage2 boot-library project: its
slices’ registered ids become the compiler’s global package db,
which consumer projects’ plan-time dummy ` ghc-pkg dump ` must be
able to predict (an ` extra-packages: ` slice registers an
unpredictable hashed id instead)\.  Only meaningful with
` builderVersion = 2 `\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.options\.withBuildCompiler



Pass a *build*-platform dummy ` ghc ` + ` ghc-pkg ` to ` make-install-plan `
during plan-to-nix, via ` --with-build-compiler ` / ` --with-build-hc-pkg `
(the stable-haskell cabal fork’s cross “stage” system,
haskell/cabal\#11179)\.

The build dummy’s ` ghc --info ` reports the build (native) platform and
its ` ghc-pkg dump --global ` lists the build boot libraries (especially
` ghc-internal `) as installed\.  That satisfies a source project’s
` constraints: build:any.ghc-internal installed ` and lets cabal resolve
build-tool-depends (e\.g\. ` hsc2hs `) in the build scope, reusing the
installed build-stage ` process `/` base ` rather than rebuilding them —
breaking cross build-tool cycles (e\.g\. the Windows
` Win32 -> hsc2hs -> process -> Win32 ` cycle) without the full Hackage
index\.  Off by default; projects that don’t set it get no
` --with-build-compiler ` (unchanged behaviour)\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.overrides



haskell\.nix ` modules ` to add to the project\. Use it for anything
the common options do not cover\. Two definitions concatenate
rather than replace one another\.



*Type:*
list of unspecified value



*Default:*

```nix
[ ]
```



*Example:*

```
[ { packages.my-dep.flags.debug = true; } ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.project



The built project as haskell\.nix returns it: ` hsPkgs `, ` shell `,
` projectCross ` per cross platform, ` plan-nix `, and the rest\. A
replacement value must be a haskell\.nix project too: it answers
` appendModule `, ` shell ` and ` pkg-set `\.

The shell is haskell\.nix’s own, with the common ` shell.shellHook `
appended and ` shell.withHoogle ` applied\. Both go through
` overrideAttrs `, so neither is evaluated unless the shell is\.

With ` fine-grained ` on and selecting a package, the project is
re-evaluated with a module restoring each selected library from
its plan\. The plans read the project as set here, whose
components differ from the final ones only by that restore\.



*Type:*
raw value



*Default:*

```
config.haskell-nix.haskell-nix.project
  (the haskell-nix.options that are set, each with its own priority)
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.hackage



A generated hackage index that makes ` hackage-overlays ` visible to
the cabal solver\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.hackage\.package-overlays



Project modules that force each overlaid package’s ` src ` to
its local source\.



*Type:*
list of module



*Default:*

```
package-overlays from <nix-haskell>/libs/haskell-nix/hackage-driver.nix
```



*Example:*

```
[ { packages.reflex-dom.src = lib.mkForce ./deps/reflex-dom; } ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.hackage\.extra-hackage-tarballs



The generated hackage index tarballs, keyed by repository
name\.



*Type:*
attribute set of package



*Default:*

```
extra-hackage-tarballs from <nix-haskell>/libs/haskell-nix/hackage-driver.nix
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.hackage\.extra-hackages



The imported hackage expressions the cabal solver reads
beside the real index\. haskell\.nix merges each one over its
hackage set\.



*Type:*
list of (attribute set)



*Default:*

```
extra-hackages from <nix-haskell>/libs/haskell-nix/hackage-driver.nix
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.source-repository-packages



` source-repository-package ` stanzas and the ` inputMap ` entries
that pin their sources, generated from the common
` source-repository-packages `\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.source-repository-packages\.cabalProject



The generated ` source-repository-package ` stanzas, as
cabal\.project lines to append\.



*Type:*
list of string



*Default:*

```
cabalProject from <nix-haskell>/libs/cabal.nix source-repository-packages
```



*Example:*

```
[ ''
  source-repository-package
    type: git
    location: https://github.com/reflex-frp/reflex-dom
    tag: HEAD
'' ]
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.source-repository-packages\.inputMap



Pins each generated stanza’s ` location ` to its fetched
source\.



*Type:*
attribute set of (attribute set)



*Default:*

```
inputMap from <nix-haskell>/libs/cabal.nix source-repository-packages
```



*Example:*

```
{ "https://github.com/reflex-frp/reflex-dom" = { outPath = ./deps/reflex-dom; rev = "HEAD"; }; }
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## haskell-nix\.stages\.src



` src-cleaned `, with the ` extraCabalProject ` lines and the
generated ` source-repository-package ` stanzas appended to its
` cabal.project `\. The driver builds the project from this\.



*Type:*
absolute path



*Default:*

```
<nix-haskell>/libs/haskell-nix/src-driver.nix
```

*Declared by:*
 - [<nix-haskell>/modules/haskell\.nix](file://<nix-haskell>/modules/haskell.nix)



## inputMap



Maps a url named in the cabal\.project file to its source, so the
source resolves without fetching\. For a ` source-repository-package `
stanza, the driver checks the entry’s ` .rev ` attribute against the
stanza’s ` tag `\.



*Type:*
attribute set



*Default:*

```nix
{ }
```



*Example:*

```
  inputMap = {
    "{url}/{rev/ref}" = dep_src;
    "https://github.com/obsidiansystems/obelisk-oauth.git/a528c0542e9c30851e7c4542468a053fa5e482ef" = thunkSource ./dep/{thunk};
  };
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## inputs



Sources of dependencies, keyed the way flake inputs are\. An entry
accepts whatever a flake input can be: a flake input, a store path,
a checkout, or a packed thunk\. Entries missing here fall back to
nix-haskell’s own ` inputs.nix `\. An entry that is not a source, such as the ` pkgs `
package set, passes through unchanged\.



*Type:*
attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```
{ ghc-wasm-meta = ./deps/ghc-wasm-meta; }
```

*Declared by:*
 - [<nix-haskell>/modules/inputs\.nix](file://<nix-haskell>/modules/inputs.nix)



## isGhcjs



Whether the project targets GHCJS, natively or through
cross-compilation\. When true, Node\.js joins
` shell.buildInputs `\.



*Type:*
boolean



*Default:*
` true ` when the host platform is GHCJS, or when
` shell.crossPlatforms ` selects ` ghcjs `\.

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## isWasm



Whether the project targets wasm, natively or through
cross-compilation\. When true, Node\.js joins
` shell.buildInputs `\.



*Type:*
boolean



*Default:*
` true ` when the host platform is wasm, or when
` shell.crossPlatforms ` selects a platform whose name contains
` wasm ` or starts with ` wasi `\.

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)



## js-optimize



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

A linked ` .jsexe ` directory with its ` all.js ` closure-compiled\. The
rest of the directory is copied unchanged\. It takes the directory,
not the package that carries it:

```
js-optimize {
  platform = "ghcjs";
  package = "frontend";
  exe = "frontend";
  jsexe = "${frontend}/bin/frontend.jsexe";
}
```

` platform `, ` package ` and ` exe ` are only lookup keys for the
settings\. Each can be left out, and an omitted key states nothing\.

Each field of the ` closure-compiler ` settings resolves on its own\.
The most specific layer that states a field decides it, in this
order:

 1. ` platforms.<platform>.packages.<package>.components.exes.<exe>.closure-compiler `
 2. ` platforms.<platform>.packages.<package>.closure-compiler `
 3. ` platforms.<platform>.closure-compiler `
 4. ` packages.<package>.components.exes.<exe>.closure-compiler `,
    then ` packages.<package>.closure-compiler `
 5. ` closure-compiler ` at the top level, the only layer that holds
    every field\.

The settings come from the project’s own values, not a driver’s\.
This function runs on a built artifact, outside any driver\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/bundle-optimizer/closure-compiler/run.nix, run with the settings the named target, package and executable resolve to
```

*Declared by:*
 - [<nix-haskell>/modules/cross/ghcjs](file://<nix-haskell>/modules/cross/ghcjs)



## name



Optional project name\. It improves error messages, and the nixpkgs
driver names the dev shell with it\.



*Type:*
null or string



*Default:*
the base name of ` src `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## native-ldflags-hook



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The shell hook that keeps native and cross link flags apart\. Each
driver calls it with ` ghcs `, the cross compilers of the platforms
` shell.crossPlatforms ` selects\. The default drops every ` -L ` path
that names one of their target prefixes from ` NIX_LDFLAGS ` and
` NIX_LDFLAGS_FOR_TARGET `\. It writes nothing when no compiler has a
prefix\. The unfiltered values stay in the environment for the cross
wrappers to start from\.



*Type:*
function that evaluates to a(n) strings concatenated with “\\n”



*Default:*

```
<nix-haskell>/libs/cross/native-ldflags-hook.nix
```



*Example:*

```
{ ghcs }: ""
```

*Declared by:*
 - [<nix-haskell>/modules/cross](file://<nix-haskell>/modules/cross)



## nixpkgs\.compiler-version



The version of the compiler this driver builds with\. Both drivers
answer to the same name, and each answers for itself\. They mirror
` compiler ` separately and fall back to different compilers of
their own\. A project that wants to know what it builds against
asks the driver:

```
config.<driver>.compiler-version
```



*Type:*
string



*Default:*
the version ` compiler.version ` states, or the one carried by the
compiler the driver resolves: the package a project brought, or the
` ghc ` of the package set it selected

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.cross-compiler



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The compiler this driver builds a cross target with, by
` pkgs.pkgsCross ` name\. Both drivers answer to the same name\. A
step that needs the compiler an artifact was built with, as
` wasm-jsffi ` does, asks the same way whichever driver built the
artifact:

```
config.<driver>.cross-compiler "wasi32"
```



*Type:*
function that evaluates to a(n) package



*Default:*

```
platform: config.nixpkgs.project.projectCross.<platform>.haskellPackages.ghc
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.cross-exe



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

What this driver builds an executable into, for one cross target\.
Both drivers answer to the same name\. The answer carries the
executable at ` bin/<exe> `\. A wasm target’s binary sits at
` bin/<exe>.wasm `, and a javascript target’s linked directory at
` bin/<exe>.jsexe `\. ` bundles ` optimizes this result\.

This driver builds one derivation per package, so the executable’s
own name does not affect the lookup\. The function takes it only to
keep the one interface both drivers answer to\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
{ platform, package, exe }:
  config.nixpkgs.project.projectCross.<platform>.packages.<package>
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.default-compiler



The ` compiler.name ` this driver falls back to when no
` compiler.package ` is set\. A project’s own ` compiler.name `
overrides it\. No stackage snapshot covers ghc 9\.14 yet, so the
nixpkgs ghc914 package set has neither consistent bounds nor
cached builds\.



*Type:*
string



*Default:*

```nix
"ghc912"
```



*Example:*

```nix
"ghc910"
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.haskellPackages



The base Haskell package set, before the driver adds the
project’s packages and overrides\.



*Type:*
raw value



*Default:*

```
config.nixpkgs.pkgs.haskell.packages.${config.nixpkgs.compiler.name}
```

A compiler package replaces that set’s ` ghc ` instead, preferring
the set of its own major\.minor\.patch version\.



*Example:*

```
pkgs.haskell.packages.ghc912
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options



nixpkgs-specific project options\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.package-arguments



mkDerivation arguments set per package, applied with
` overrideCabal ` after every tweak the driver generates and
before ` overrides `\. An entry replaces the argument’s value
whole\. This covers arguments and phase hooks the ` packages `
fields do not name\. The haskell\.nix counterpart is a module
in ` haskell-nix.overrides `\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```
{ reflex-todomvc.postInstall = "cp -r static $out"; }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.package-steps



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The ` drv -> drv ` steps that apply a package’s ` packages `
entry, in order\. The call carries:

 - ` name `, the package name
 - ` tweaks `, the platform-merged ` packages ` entry
 - ` generated `, true when cabal2nix generated the expression
   and already applied its cabal flags
 - ` compose `, the set’s ` haskell.lib.compose `

Replace it to add a step, reorder the steps, or apply a
field the shipped steps do not know\.



*Type:*
function that evaluates to a(n) list of raw value



*Default:*

```
<nix-haskell>/libs/nixpkgs/package-steps.nix
```



*Example:*

```
args: import "${nix-haskell-libs}/nixpkgs/package-steps.nix" { inherit lib; } args
  ++ [ args.compose.disableLibraryProfiling ]
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.packages



Explicit map of the project’s local packages, keyed by cabal
package name\. The map replaces discovery\.



*Type:*
null or (attribute set of (submodule))



*Default:*

```nix
null
```



*Example:*

```
{
  common.subdir = "common";
  frontend.subdir = "frontend";
}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.packages\.\<name>\.subdir



Directory of the package within the project source\.



*Type:*
string



*Default:*

```nix
"."
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cabal2nix-options



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Builds the option string ` callCabal2nixWithOptions `
generates a package expression with\. The call carries:

 - ` name `, the package name
 - ` external `, true for a package rooted outside the project
 - ` tweaks `, the platform-merged ` packages ` entry, ` {} ` when
   there is none
 - ` extra-package-defaults `

The default emits ` --flag `,
` --no-check ` and ` --no-haddock `\. Replace it to add a flag
nothing else emits, such as ` --jailbreak `, ` --benchmark ` or
` --hpack `\.



*Type:*
function that evaluates to a(n) string



*Default:*

```
<nix-haskell>/libs/nixpkgs/cabal2nix-options.nix
```



*Example:*

```
args: "--jailbreak " + import "${nix-haskell-libs}/nixpkgs/cabal2nix-options.nix" { inherit lib; } args
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cross-ghc-env



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Wraps a cross compiler with the given packages in its
package database, the cross counterpart of ` shellFor `’s
native environment\. The call carries:

 - ` ghc `, the cross compiler
 - ` packages `, the packages to register
 - ` pkgs `, what the wrapper is built with

The default does not use ` ghcWithPackages `\. That
function aims the compiler at a library directory named
after the version, so it cannot wrap a relocatable bindist\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/nixpkgs/cross-ghc-env.nix
```



*Example:*

```
{ ghc, packages, pkgs }: ghc
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cross-package-defaults



Defaults applied to every package of a cross set the driver
builds itself (` nixpkgs.pkgsCross `), the set a compiler
needs when it brings its own toolchain\. The project’s own
` packages.<name> ` settings take priority, since the driver
applies them after\. There is no field for tests or
benchmarks\. A cross set cannot run what it builds, so both
stay off\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cross-package-defaults\.haddock



Build documentation\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cross-package-defaults\.jailbreak



Lift version bounds (` haskell.lib.doJailbreak `)\. A cross
set has no solver to satisfy them with\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.cross-package-defaults\.profiling



Build profiling libraries\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.discover-packages



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Finds the project’s local packages\. The result is
` { <name> = { subdir; src; }; } `\. The call carries:

 - ` src `, the cleaned project source
 - ` explicit `, the ` packages ` option’s map, ` null ` when
   unset

The default takes, in order:

 1. ` explicit `, resolved against ` src `
 2. the one package at the root of ` src `

It throws when there is neither\. Replace it for a layout
the default cannot find, such as globs or a multi-package
tree with no explicit map\.



*Type:*
function that evaluates to a(n) attribute set of (attribute set)



*Default:*

```
<nix-haskell>/libs/nixpkgs/project-file.nix: discover
```



*Example:*

```
{ src, explicit }: {
  frontend = { subdir = "frontend"; src = src + "/frontend"; };
  backend = { subdir = "backend"; src = src + "/backend"; };
}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.evaluate-condition



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Evaluates the ` condition ` of a ` source-repository-packages `
entry against the target platform\. The call carries:

 - ` condition `, the condition string
 - ` hostMap `, haskell\.nix’s map for the platform, holding
   its cabal ` os ` and ` arch ` names

The default handles ` os(..) `, ` arch(..) `, ` impl(ghc ..) `,
` ! `, ` && `, ` || ` and parentheses\. It assumes ` flag(..) ` and
any other ` impl(..) ` hold, with a warning\.



*Type:*
function that evaluates to a(n) boolean



*Default:*

```
<nix-haskell>/libs/nixpkgs/condition.nix
```



*Example:*

```
{ condition, hostMap }:
  if condition == "flag(js-backend)"
  then true
  else import "${nix-haskell-libs}/nixpkgs/condition.nix" { inherit lib hostMap; } condition
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.exact-configuration



Tell Cabal every direct dependency, by the id its package
database records, and every flag the package declares\. Cabal
then resolves nothing itself and reads no version bound\.

With no bounds read, a package builds against a compiler
released after its cabal file was written\. This includes a
bound inside a conditional stanza, which ` jailbreak ` cannot
reach\.

The haskell\.nix driver configures every package this way\.
That is why ` allow-newer ` in a cabal\.project takes effect in
that driver and not in this one\.

A flag the project states in ` packages.<name>.flags ` still
wins\. The generated assignments go first, and Cabal takes
the last assignment of a flag\.

The default follows ` use-plan ` unless the project sets this
option\. A plan read from a cabal\.project brings in the
packages that file’s ` allow-newer ` was written for\. This
driver has no other way past their bounds\. Set the option
explicitly to break the link, in either direction\.



*Type:*
boolean



*Default:*
` nixpkgs.options.use-plan `

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.exact-configuration-hook



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The shell text ` exact-configuration ` appends to each
package’s ` preConfigure `\. The text assembles the exact
` --dependency ` list from the compiler’s package databases,
so cabal resolves against installed packages instead of
version bounds\. The call carries ` ghc `, the executable name
the script reads the databases with\. The hook runs only
while ` exact-configuration ` is on\.



*Type:*
function that evaluates to a(n) strings concatenated with “\\n”



*Default:*

```
<nix-haskell>/libs/nixpkgs/exact-configuration.nix
```



*Example:*

```
args: import "${nix-haskell-libs}/nixpkgs/exact-configuration.nix" args + "echo exact configuration written\n"
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.extra-package-defaults



Defaults applied to packages rooted outside the project
source:

 - a ` source-repository-packages ` entry
 - a ` hackage-overlays ` entry

This driver has no solver, so their version bounds usually
need lifting\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.extra-package-defaults\.check



Run the test suites of these packages\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.extra-package-defaults\.haddock



Build the documentation of these packages\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.extra-package-defaults\.jailbreak



Lift version bounds (` haskell.lib.doJailbreak `)\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.fetch-stanza-source



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Fetches the source a cabal\.project
` source-repository-package ` stanza names\. The call carries:

 - ` stanza `, the parsed stanza, with its ` url `, ` ref ` or
   ` rev `, ` sha256 ` and ` subdirs `
 - ` inputMap `
 - ` pkgs `

The default takes, in order:

 1. ` inputMap."<url>/<rev>" ` (rev falls back to the ref)
 2. ` inputMap.<url> `
 3. ` pkgs.fetchgit `, when the stanza carries a sha256
 4. ` builtins.fetchGit `

Replace it to fetch through another tool or a mirror\.



*Type:*
function that evaluates to a(n) raw value



*Default:*

```
<nix-haskell>/libs/nixpkgs/fetch-stanza-source.nix
```



*Example:*

```
{ stanza, inputMap, pkgs }:
  inputMap.${stanza.url} or (throw "unpinned source-repository-package: ${stanza.url}")
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.haskell-packages-for



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The base Haskell package set for one platform, before the
driver adds the project’s packages and overrides\. The call
carries:

 - ` pkgs `, that platform’s package set
 - ` compiler `, its resolved compiler entry

` haskellPackages ` replaces the native set only\. This
function also builds the set of every cross platform\.



*Type:*
function that evaluates to a(n) raw value



*Default:*

```
<nix-haskell>/libs/nixpkgs/haskell-packages.nix
```



*Example:*

```
{ pkgs, compiler }: pkgs.haskell.packages.${compiler.stockName}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.overrides



Overlays over the Haskell package set (` self: super: { ... } `),
applied after everything the driver generates, and before the
fine-grained and content-addressing wraps\. Use it for anything
the common options do not cover\.



*Type:*
list of raw value



*Default:*

```nix
[ ]
```



*Example:*

```
[ (self: super: { my-dep = pkgs.haskell.lib.dontCheck super.my-dep; }) ]
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.project-overlays



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The overlays that extend the package set\. The call’s
` overlays ` field carries every generated overlay, with
` overrides ` last, then the fine-grained wrap and the
content-addressing wrap\. Replace it to prepend, reorder, drop
or wrap them\.



*Type:*
function that evaluates to a(n) list of raw value



*Default:*

```
{ overlays }: overlays
```



*Example:*

```
{ overlays }: [ (self: super: { chrome-test-utils = null; }) ] ++ overlays
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.project-text



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Assembles the project text the driver reads
` source-repository-package ` stanzas from\. The call carries:

 - ` projectFile `, the project file’s text, ` null ` when there
   is none
 - ` cabalProject `
 - ` cabalProjectLocal `
 - ` extraCabalProject `

In the default ` cabalProject ` replaces the file text, and
` cabalProjectLocal ` and the ` extraCabalProject ` lines
follow it\.



*Type:*
function that evaluates to a(n) string



*Default:*

```
<nix-haskell>/libs/nixpkgs/project-text.nix
```



*Example:*

```
{ projectFile, extraCabalProject, ... }:
  lib.concatStringsSep "\n" (lib.optional (projectFile != null) projectFile ++ extraCabalProject)
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.resolve-shell-tool



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

Resolves one ` shell.tools ` entry to the package that provides
it\. The call carries:

 - ` name `, the tool’s name
 - ` request `, the entry’s value, a version request
 - ` tool-packages `
 - ` pkgs `
 - ` haskellPackages `, the project’s extended set

The default ignores the request, because honoring one needs
a solver\. It takes the first source that has the name, and
throws when none does\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/nixpkgs/resolve-shell-tool.nix
```



*Example:*

```
{ name, haskellPackages, ... }: haskellPackages.${name}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.shell-arguments



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The arguments the shell is built from\. That is what
` shellFor ` receives, with ` shellFor-args ` already merged in\.
Replace it to edit a field in place\. The same field set
through ` shellFor-args ` replaces the whole field\.



*Type:*
function that evaluates to a(n) (attribute set)



*Default:*

```
{ args }: args
```



*Example:*

```
{ args }: args // { nativeBuildInputs = args.nativeBuildInputs ++ [ pkgs.sqlite ]; }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.shellFor-args



Extra arguments passed to ` shellFor ` verbatim
(` extraDependencies `, ` doBenchmark `, …)\.



*Type:*
attribute set



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  doBenchmark = true;
}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.tool-packages



Overrides for ` shell.tools ` resolution, keyed by tool name\.
The driver takes the first source that has the name:

 1. this map
 2. ` pkgs.<name> `
 3. the Haskell package set

It ignores version requests, since nixpkgs carries a single
version\. ` cabal ` is here because the tool’s name is not the
name of the package carrying it\. An entry of the project’s
own replaces it\.



*Type:*
attribute set of package



*Default:*

```
{ cabal = config.nixpkgs.pkgs.cabal-install; }
```



*Example:*

```
{ haskell-language-server = pkgs.haskell-language-server; }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.options\.use-plan



Take the project’s structure (local packages, their
directories, source-repository-packages) from the cabal
plan of the haskell\.nix driver instead of the root of the
source\. The plan is cabal’s own reading of cabal\.project,
so globs, optional-packages and conditionals are exact\.
The cost is evaluating the haskell\.nix toolchain (import
from derivation)\. The driver still builds the packages
from nixpkgs\.

This turns ` exact-configuration ` on by default\. A plan
brings in packages with version bounds this driver has no
solver to satisfy, so reading a cabal\.project needs the
bound relief as well\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.pkgs

The nixpkgs package set the driver builds with\.



*Type:*
raw value



*Default:*

```
config.inputs.pkgs
```



*Example:*

```
config.inputs.pkgs.appendOverlays [ my-overlay ]
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.pkgsCross



Cross package sets for ` project.projectCross `, keyed by
` pkgs.pkgsCross ` platform name\. An entry replaces the package set
the driver would otherwise take from ` pkgs.pkgsCross `\. A compiler
bringing its own toolchain needs the replacement, since that
toolchain has to become the whole set’s\.



*Type:*
attribute set of raw value



*Default:*

```
<nix-haskell>/libs/nixpkgs/cross-pkgs.nix
```

for every ` compiler.platforms ` entry carrying a ` toolchain `: a
package set for that platform whose whole toolchain is the
compiler’s own, built non-static so a build can use the
compiler’s shared libraries\. A platform without an entry gets
none, and the driver falls back to ` pkgs.pkgsCross.<platform> `\.



*Example:*

```
{ wasi32 = my-wasi-pkgs; }
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## nixpkgs\.project



The built project: ` packages ` (the project’s own packages),
` haskellPackages ` (the full extended set), ` shell `, ` projectCross `
(per ` pkgsCross ` platform) and ` ghcWithPackages `\.



*Type:*
raw value



*Default:*

```
import <nix-haskell>/libs/nixpkgs/driver.nix {
  inherit lib;
  pkgs = config.nixpkgs.pkgs;
  haskellPackages = config.nixpkgs.haskellPackages;
  common = config.nixpkgs;
  options = config.nixpkgs.options;
  haskell-nix-src = config.inputs."haskell-nix";
  haskell-nix = config."haskell-nix";
  cross-wrappers = config.cross-wrappers;
  native-ldflags-hook = config.native-ldflags-hook;
}
```

*Declared by:*
 - [<nix-haskell>/modules/nixpkgs](file://<nix-haskell>/modules/nixpkgs)



## optimizations\.O2



Enable -O2: GHC applies every non-dangerous optimisation, at the
cost of longer compile times\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.all



Enable every optimization flag in this module\. Each flag can still
be turned off on its own\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.cross-module-specialise



Enable -fcross-module-specialise: specialise INLINABLE overloaded
functions imported from other modules for the types at which they
are called\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.expose-all-unfoldings



Enable -fexpose-all-unfoldings: write every function’s unfolding
into the interface file, even large or recursive ones, so other
modules can inline and specialise them\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.extra



Extra GHC flags by literal spelling:

 - a true value emits its key after the named rows, and GHC takes
   the last flag given
 - a false value emits nothing

Entries are independent of ` all `\.



*Type:*
attribute set of boolean



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  "-fllvm" = true;
}
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.late-specialise



Enable -flate-specialise: run one more specialisation pass late in
the pipeline\. It can catch opportunities that earlier specialisation
and inlining exposed\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.specialise



Enable -fspecialise: specialise each overloaded function for the
types at which the defining module calls it\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## optimizations\.specialise-aggressively



Enable -fspecialise-aggressively: specialise any overloaded function
whose unfolding is available, not only INLINABLE ones\. This may grow
code size significantly\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/optimizations\.nix](file://<nix-haskell>/modules/optimizations.nix)



## overlays



Overlays on the whole config, ` final: prev: `, each returning
option values to merge in\. Each gets its own evaluation pass and
lands one priority above the definition that won before it\.



*Type:*
list of (overlay function)



*Default:*

```nix
[ ]
```



*Example:*

```
[ (final: prev: { inputs.pkgs = prev.inputs.pkgs.appendOverlays [ my-overlay ]; }) ]
```

*Declared by:*
 - [<nix-haskell>/modules/overlays\.nix](file://<nix-haskell>/modules/overlays.nix)



## patches\.jsaddle-wasm\.enable



Whether to enable the jsaddle-wasm ` initialSyncDepth ` patch\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/patches/jsaddle-wasm](file://<nix-haskell>/modules/patches/jsaddle-wasm)



## patches\.splitmix\.enable



Whether to enable the splitmix patch for GHC’s javascript backend\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/patches/splitmix](file://<nix-haskell>/modules/patches/splitmix)



## platforms



Per-platform customization, keyed by ` pkgs.pkgsCross ` platform name
(the keys of ` shell.crossPlatforms ` and ` projectCross `)\.

A cabal file or project file can make a package’s flags, and through
them its dependencies, conditional on the platform\. Each driver
handles that differently:

 - haskell\.nix follows those conditionals through its solver
 - nixpkgs has no solver, so state here what the conditionals would
   have decided

The flags reach the point where a package’s dependencies are
computed, not only its configuration\.

` wasm-opt ` and ` closure-compiler ` are the bundle optimizer settings
for whatever is built for this target\. The ` packages ` entries under
them narrow a setting to one package, and their ` components.exes `
entries to one executable of it\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```



*Example:*

```
{
  wasi32.wasm-opt.level = "z";
  wasi32.packages.reflex-dom.flags.use-warp = false;
}
```

*Declared by:*
 - [<nix-haskell>/modules/patches](file://<nix-haskell>/modules/patches)
 - [<nix-haskell>/modules/compilers](file://<nix-haskell>/modules/compilers)
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages



Per-package customization for this platform only, merged
over the project-wide ` packages `\. The fields are the same,
with ` bundles ` added: what a driver built for this target,
in the form that ships\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```



*Example:*

```
{
  splitmix.patches = [ ./splitmix-js.patch ];
  reflex-dom-core.doCheck = false;
  my-app.flags.production = true;
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableDeadCodeElimination



Whether to eliminate unused code at link time\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableLibraryForGhci



Whether to build a pre-linked object of the library for loading into GHCi\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableLibraryProfiling



Whether to build the package’s library with profiling support\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableProfiling



Whether to build the whole package with profiling support\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableSeparateDataOutput



Whether to install the package’s data files into a separate output\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableShared



Whether to build a shared library\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.enableStatic



Whether to build a static library\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.bundle-optimizers



Settings layers for optimizer tools a project registered through an
imported cross-target module: tool name, then field, then value\.
The bundled tools use their typed ` wasm-opt ` and ` closure-compiler `
options beside this instead\. A field absent here states nothing\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  probe-opt = {
    level = 2;
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.bundles



What this package’s executables are shipped as for this
target, keyed by the name each carries in
` components.exes `\. The whole set can be read at once,
without naming each executable again\.



*Type:*
attribute set of (submodule)



*Default:*
one entry per executable named under ` components.exes `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.bundles\.\<name>\.jsffi



The ` ghc_wasm_jsffi.js ` without which this target’s binary
cannot be instantiated\. ` wasm-jsffi ` reads it out of the binary
as linked, not out of ` optimized `, because the optimizer strips
the sections the read needs\. ` null ` for every target that is
not wasm\.



*Type:*
null or package



*Default:*
` wasm-jsffi ` on the executable this driver built, with the compiler it
was built with

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.bundles\.\<name>\.optimized



The executable a driver built for this target, sent through
that target’s optimizer\. This is what a project ships\. It is
` null `:

 - for a target that has no optimizer
 - when read anywhere but through a driver



*Type:*
null or package



*Default:*
the executable this driver built for this target, through
` wasm-optimize ` or ` js-optimize `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of absolute path)



*Default:*

```nix
null
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.closure-compiler\.level



The ` --compilation_level ` closure-compiler runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
null
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components



Per-component customization, grouped by the component kind
cabal uses\. Only executables carry anything so far\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes



Bundle optimizer settings for one executable of the
package, keyed by the name cabal gives it\. They sit under
an executable rather than the package, because a bundle
belongs to one linked executable\. A package can carry
several\.

Naming an executable here also tells the haskell\.nix
driver to install that executable’s ` .jsexe ` directory,
which it otherwise leaves in the build tree\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.bundle-optimizers



Settings layers for optimizer tools a project registered through an
imported cross-target module: tool name, then field, then value\.
The bundled tools use their typed ` wasm-opt ` and ` closure-compiler `
options beside this instead\. A field absent here states nothing\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  probe-opt = {
    level = 2;
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.bundles\.jsffi



The ` ghc_wasm_jsffi.js ` without which this target’s binary
cannot be instantiated\. ` wasm-jsffi ` reads it out of the binary
as linked, not out of ` optimized `, because the optimizer strips
the sections the read needs\. ` null ` for every target that is
not wasm\.



*Type:*
null or package



*Default:*
` wasm-jsffi ` on the executable this driver built, with the compiler it
was built with

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.bundles\.optimized



The executable a driver built for this target, sent through
that target’s optimizer\. This is what a project ships\. It is
` null `:

 - for a target that has no optimizer
 - when read anywhere but through a driver



*Type:*
null or package



*Default:*
the executable this driver built for this target, through
` wasm-optimize ` or ` js-optimize `

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of absolute path)



*Default:*

```nix
null
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.closure-compiler\.level

The ` --compilation_level ` closure-compiler runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
null
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.components\.exes\.\<name>\.wasm-opt\.level



The ` -O ` level wasm-opt runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
null
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.configureFlags



Extra flags passed to ` Setup configure `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.contentAddressed



Whether to build the package content-addressed, which needs Nix’s ` ca-derivations `\. The default follows this package’s ` fine-grained.enable `, then the top-level ` content-addressed `\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doCheck



Whether to run the package’s test suites\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doCoverage



Whether to generate a coverage report for the package\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doHaddock



Whether to build the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doHoogle



Whether to generate a hoogle index for the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doHyperlinkSource



Whether to generate hyperlinked source code alongside the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.doQuickjump



Whether to generate the quickjump index of the package’s documentation\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.dontStrip



Whether to leave the produced binaries unstripped\. ` null ` leaves the default in place\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.fine-grained



Fine-grained builds for this package\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.fine-grained\.enable



Whether to build this package module by module\. ` null ` follows
the top-level ` fine-grained.enable `\. Under ` platforms ` it has no
effect, because cross platforms are never built this way\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.flags



Cabal flag assignments for the package (` true ` enables,
` false ` disables)\.



*Type:*
attribute set of boolean



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  use-warp = true;
  webkit2gtk = false;
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.ghcOptions



GHC flags for this package only\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-Wall"
  "-Werror"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.hardeningDisable



Hardening flags to disable when building the package\. ` null ` leaves the default in place\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "format"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.patches



Patches applied to the package source\.



*Type:*
list of absolute path



*Default:*

```nix
[ ]
```



*Example:*

```
[ ./splitmix.patch ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postBuild



Shell code run after the
build phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postCheck



Shell code run after the
check phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postConfigure



Shell code run after the
configure phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postHaddock



Shell code run after the
haddock phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postInstall



Shell code run after the
install phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postPatch



Shell code run after the
patch phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.postUnpack



Shell code run after the
unpack phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preBuild



Shell code run before the
build phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preCheck



Shell code run before the
check phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preConfigure



Shell code run before the
configure phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preHaddock



Shell code run before the
haddock phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preInstall



Shell code run before the
install phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.prePatch



Shell code run before the
patch phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.preUnpack



Shell code run before the
unpack phase\. ` null ` leaves the default in
place\.



*Type:*
null or strings concatenated with “\\n”



*Default:*

```nix
null
```



*Example:*

```nix
"export HOME=$TMPDIR"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.previousIntermediates



Compiled modules of an earlier build to resume from: a path
carrying ` share/haskell/<ghc-version>/<pname>-<version>/dist/build `,
which the build restores before ` Setup build `\. Modules ghc
accepts are not compiled again\. ` fine-grained ` sets this to a
plan’s output for the packages it selects, over a value set
here\.

The nixpkgs driver builds a package as one derivation and
restores the whole tree\. The haskell\.nix driver builds per
component and restores the library’s, the only component
whose build the tree holds\.



*Type:*
null or string or package



*Default:*

```nix
null
```



*Example:*

```
builtins.outputOf plan.outPath "out"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.profilingDetail



The profiling detail level\. ` null ` leaves the default in place\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"toplevel-functions"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.setupBuildFlags



Extra flags passed to ` Setup build `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.setupHaddockFlags



Extra flags passed to ` Setup haddock `\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "-v"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.src



Replacement source for the package\.



*Type:*
null or absolute path or package



*Default:*

```nix
null
```



*Example:*

```
./vendored/my-dep
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.packages\.\<name>\.wasm-opt\.level



The ` -O ` level wasm-opt runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
null
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.bundle-optimizers



Settings layers for optimizer tools a project registered through an
imported cross-target module: tool name, then field, then value\.
The bundled tools use their typed ` wasm-opt ` and ` closure-compiler `
options beside this instead\. A field absent here states nothing\.



*Type:*
attribute set of attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  probe-opt = {
    level = 2;
  };
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.closure-compiler\.enable



Whether ` js-optimize ` runs closure-compiler\. When false, ` js-optimize `
copies the jsexe through unchanged\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.closure-compiler\.externs



Files passed as ` --externs `\. They declare what the program reaches by
a name the compiler must not rename\. The jsexe’s own ` all.externs.js `
always goes ahead of these, since ADVANCED renames everything it is
not told the runtime knows by name\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of absolute path)



*Default:*

```nix
null
```



*Example:*

```
[ ./externs.js ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.closure-compiler\.extraFlags



Flags appended after the level and the externs, so one of these
overrides what they set\. Write one flag per element, with its value in
the same string\. The elements are joined into one command line\.

The default flags accept whatever syntax the linker emitted, keep the
compiler quiet, wrap the program in a function expression it may
assume nothing escapes from, ask for strict mode, and silence the
warning about names the runtime defines elsewhere\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--formatting PRETTY_PRINT"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.closure-compiler\.level



The ` --compilation_level ` closure-compiler runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “BUNDLE”, “WHITESPACE_ONLY”, “SIMPLE”, “TRANSPILE_ONLY”, “ADVANCED”



*Default:*

```nix
null
```



*Example:*

```nix
"SIMPLE"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.compilers\.ghc-wasm-meta\.enable



Whether to enable ghc-wasm-meta’s wasm GHC\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/compilers](file://<nix-haskell>/modules/compilers)



## platforms\.\<name>\.compilers\.ghc-wasm-meta\.flavour



The GHC series to take from the pin\.



*Type:*
string



*Example:*

```nix
"9.12"
```

*Declared by:*
 - [<nix-haskell>/modules/compilers](file://<nix-haskell>/modules/compilers)



## platforms\.\<name>\.compilers\.ghc-wasm-meta\.version



The full version of a nightly bindist\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"9.12.4.20260731"
```

*Declared by:*
 - [<nix-haskell>/modules/compilers](file://<nix-haskell>/modules/compilers)



## platforms\.\<name>\.patches\.jsaddle-wasm\.enable



Whether to enable the jsaddle-wasm ` initialSyncDepth ` patch\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/patches](file://<nix-haskell>/modules/patches)



## platforms\.\<name>\.patches\.splitmix\.enable



Whether to enable the splitmix patch for GHC’s javascript backend\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/patches](file://<nix-haskell>/modules/patches)



## platforms\.\<name>\.wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or boolean



*Default:*

```nix
null
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or (list of string)



*Default:*

```nix
null
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## platforms\.\<name>\.wasm-opt\.level



The ` -O ` level wasm-opt runs at\.

` null ` states nothing and leaves the field to the layer beneath it, and last to the tool’s own settings at the top level\.



*Type:*
null or one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
null
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## sha256map



Hashes for the sources that ` source-repository-package ` stanzas in
the cabal\.project name\. An alternative to ` --sha256 ` comments in
that file\.

Keys are stanza ` location ` URLs\. The value depends on the block:

 - for a ` source-repository-package `, an attribute set from the
   stanza’s ` tag ` to the sha256 of the source
 - for a ` repository ` block, the hash string itself



*Type:*
null or (attribute set of (string or attribute set of string))



*Default:*

```nix
null
```



*Example:*

```
  sha256map = {
    "url"."rev/ref" = "hash"
    "https://github.com/jgm/pandoc-citeproc"."0.17" = "0dxx8cp2xndpw3jwiawch2dkrkp15mil7pyx7dvd810pwc22pm2q";
    "https://github.com/obsidiansystems/obelisk-oauth.git"."a528c0542e9c30851e7c4542468a053fa5e482ef" = lib.fakeHash;
  };
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell



The development shell\.



*Type:*
submodule



*Default:*

```nix
{ }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.packages



Package selection function\. It takes a set of Haskell packages
and returns a subset\. The selected packages and all of their
dependencies appear in ` ghc-pkg list `\.

An entry is a package or a package name (a string)\. Use a name
for a package whose availability depends on the platform\.



*Type:*
null or unspecified value



*Default:*
` null ` (selects every local package that is not a
` source-repository-packages ` entry)



*Example:*

````
ps: with ps; [
  common
  frontend
  "backend" # Provided by name so that it is only included when it's among `ps`
]
````

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.buildInputs



Extra packages available in the shell\.



*Type:*
list of package



*Default:*

```nix
[ ]
```



*Example:*

```
[ pkgs.sqlite ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.crossPlatforms



Selects the cross-compilation targets from an attribute set
keyed by ` pkgs.pkgsCross ` platform names\.



*Type:*
unspecified value



*Default:*

```
ps: []
```



*Example:*

```
ps: with ps; [ ghcjs wasi32 ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.nativeBuildInputs



Extra native packages available in the shell\.



*Type:*
list of package



*Default:*

```nix
[ ]
```



*Example:*

```
[ pkgs.pkg-config ]
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.shellHook



Shell hook to run when entering the shell\.



*Type:*
strings concatenated with “\\n”



*Default:*

```nix
""
```



*Example:*

```nix
"export MY_APP_PORT=8000"
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.tools



Haskell tools available in the shell, keyed by executable name\.
The value is one of:

 - a version request such as ` "latest" `
 - a version string
 - a tool argument set



*Type:*
attribute set of raw value



*Default:*

```nix
{ }
```



*Example:*

```
{ cabal = "latest"; haskell-language-server = "latest"; }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## shell\.withHoogle



Provide a hoogle database over the shell’s package set\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## source-repository-packages



Local packages to add to the project\. A source is anything ` inputs `
accepts\. A packed thunk directory can be given as-is and resolves
to the source it pins\.

` subdir ` selects packages within the source, so a multi-package
repository needs one entry rather than one per package\.



*Type:*
attribute set of (absolute path or (attribute set))



*Default:*

```nix
{ }
```



*Example:*

```
{
  obelisk-frontend = deps.obelisk + "/lib/frontend";
  obelisk-backend = {
    src = deps.obelisk + "/lib/backend";
    condition = "!arch(javascript)";
  };

  reflex-dom = deps.reflex-dom + "/reflex-dom";
  reflex-dom-core = deps.reflex-dom + "/reflex-dom-core";
  reflex = deps.reflex;
}
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## src



The project source: the tree holding the cabal project file and the
packages it names\.

 - A path is copied into the store, filtered first when ` clean-src `
   is enabled\.
 - A derivation or a store path is used as it is, because whatever
   produced it already chose what it contains\.



*Type:*
absolute path or package



*Example:*

```nix
"./."
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## src-cleaned



` src ` with build artifacts filtered out, or ` src ` itself when
` clean-src ` is disabled\. The drivers build the project from this\.



*Type:*
absolute path or package *(read only)*



*Default:*

```
  import ../../libs/clean-source.nix { inherit pkgs; } {
    src = config.src;
    name = config.name;
    ignoreFiles = config.clean-src-ignore-files;
    patterns = config.clean-src-patterns;
  }
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## system



The system the project is built on\. Each driver instantiates its
package set for this system, and cross target names are relative
to it\.



*Type:*
string



*Default:*

```nix
''
  builtins.currentSystem
''
```

*Declared by:*
 - [<nix-haskell>/modules/common](file://<nix-haskell>/modules/common)



## wasm-jsffi



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

The ` ghc_wasm_jsffi.js ` without which a GHC-built wasm module cannot
be instantiated, read out of the binary by the compiler that built
it:

```
wasm-jsffi {
  ghc = config.<driver>.cross-compiler "wasi32";
  wasm = "${frontend}/bin/frontend.wasm";
}
```

The compiler must be the one that produced the binary, and
` <driver>.cross-compiler ` names that compiler\. Run this on the
binary as linked, before ` wasm-optimize ` strips the sections it
reads\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/cross/wasm-jsffi.nix
```

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)



## wasm-opt\.enable



Whether ` wasm-optimize ` runs wasm-opt and the strip that follows it\.
When false, ` wasm-optimize ` copies its input through, so a caller
installs the same path either way\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)



## wasm-opt\.extraFlags



Flags appended after ` -all -O<level> `, so one of these overrides what
the level sets\. Write one flag per element, with its value in the same
string\. The elements are joined into one command line\.

The default flags set the optimize level of ` -O2 ` at the shrink level
of ` -O1 `, drop the memory a module never reads, discard debug
information, and repeat the passes until they find nothing more\.



*Type:*
list of string



*Default:*

```nix
[
  "-ol 2"
  "-s 1"
  "--low-memory-unused"
  "--strip-dwarf"
  "--converge"
]
```



*Example:*

```nix
[
  "--enable-bulk-memory"
]
```

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)



## wasm-opt\.level



The ` -O ` level wasm-opt runs at\.



*Type:*
one of “0”, “1”, “2”, “3”, “4”, “s”, “z”



*Default:*

```nix
"2"
```



*Example:*

```nix
"z"
```

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)



## wasm-optimize



**A function, not a setting\.** A project calls it and uses the
result\. Assign it only to replace what the call does\.

A wasm binary optimized and stripped\. It takes the file, not the
package that carries it\. It yields the file, not a directory
holding it, so the caller installs it under any name:

```
wasm-optimize {
  platform = "wasi32";
  package = "frontend";
  exe = "frontend";
  wasm = "${frontend}/bin/frontend.wasm";
}
```

` platform `, ` package ` and ` exe ` are only lookup keys for the
settings\. Each can be left out, and an omitted key states nothing\.

Each field of the ` wasm-opt ` settings resolves on its own\.
The most specific layer that states a field decides it, in this
order:

 1. ` platforms.<platform>.packages.<package>.components.exes.<exe>.wasm-opt `
 2. ` platforms.<platform>.packages.<package>.wasm-opt `
 3. ` platforms.<platform>.wasm-opt `
 4. ` packages.<package>.components.exes.<exe>.wasm-opt `,
    then ` packages.<package>.wasm-opt `
 5. ` wasm-opt ` at the top level, the only layer that holds
    every field\.

The settings come from the project’s own values, not a driver’s\.
This function runs on a built artifact, outside any driver\.



*Type:*
function that evaluates to a(n) package



*Default:*

```
<nix-haskell>/libs/bundle-optimizer/wasm-opt/run.nix, run with the settings the named target, package and executable resolve to
```

*Declared by:*
 - [<nix-haskell>/modules/cross/wasm](file://<nix-haskell>/modules/cross/wasm)


