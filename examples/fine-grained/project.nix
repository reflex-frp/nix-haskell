{

  name = "fine-grained";
  src = ./.;

  # Haddock reads sources rather than compiled modules, so it reads every
  # module a second time.
  packages.fine-grained.doHaddock = false;

  fine-grained.enable = "local";

}
