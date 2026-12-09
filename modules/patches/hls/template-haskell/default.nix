# haskell.nix can generate non-unique unit IDs, ultimately leading to
# undefined symbol errors from HLS when using Template Haskell. So we force
# HLS dependencies to have distinct IDs. We can remove this workaround when
# we switch to haskell.nix's v2 builder.
{ drivers ? null }: { lib, ... }: with lib;
let
  toolModules = spec:
    if isString spec then [{ version = spec; }]
    else if isList spec then spec
    else [ spec ];
in
{
  overlays = mkIf (drivers == null || elem "haskell-nix" drivers) (mkAfter [
    (final: prev:
      let tools = prev.haskell-nix.options.shell.tools; in
      optionalAttrs (tools ? haskell-language-server) {
        haskell-nix.options.shell.tools.haskell-language-server =
          toolModules tools.haskell-language-server
          ++ [{ modules = [{ configureFlags = [ "--ipid=\\$pkgid-hls" ]; }]; }];
      })
  ]);
}
