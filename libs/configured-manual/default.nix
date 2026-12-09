# The manual of a project's configuration: every visible option, with the
# value that the project ends up with in place of its default. An option
# under a set of entries, such as `packages.<name>.flags`, is listed once as
# declared, and once per entry with that entry's value. The result is the
# command `man`:
# - `man` opens the page of every option
# - `man --set` opens the page of the options that the project sets
# - `man <option or prefix>` prints those options with their whole values
#
# An option counts as set when the project defines it above mkDefault, from
# a file outside nix-haskell. An entry counts when its option does, and its
# value differs from the declared default.
#
# Example:
#
#   import ./configured-manual { inherit pkgs options config; }
#   => a package with bin/man
{ pkgs, options, config }:

let lib = pkgs.lib;

    # nix-haskell's own checkout, which the pages name as `<nix-haskell>`.
    root = toString ../..;

    named = path: lib.replaceStrings [ root ] [ "<nix-haskell>" ] (toString path);

    declaration = path: {
      name = named path;
      url = named path;
    };

    # A hidden option that the project sets, such as a driver's mirror of
    # `packages`, is part of its configuration, so it is shown.
    documented = lib.mapAttrsRecursiveCond
      (value: !lib.isOption value)
      (_: option: if setByProject option then option // { visible = true; } else option)
      options;

    optionsDoc = pkgs.nixosOptionsDoc {
      options = documented;
      warningsAreErrors = false;
      transformOptions = doc: doc // {
        declarations = map declaration doc.declarations;
      };
    };

    # The paths of the defined entries behind an option path with
    # placeholders.
    #
    # Example:
    #   entryPaths [ ] [ "packages" "<name>" "flags" ]
    #   => [ [ "packages" "reflex-dom" "flags" ] [ "packages" "reflex-todomvc" "flags" ] ]
    #   entryPaths [ ] [ "shell" "withHoogle" ]
    #   => [ [ "shell" "withHoogle" ] ]
    entryPaths = done: rest:
      if rest == [ ]
      then [ done ]
      else if lib.head rest == placeholder
      then lib.concatMap
        (entry: entryPaths (done ++ [ entry ]) (lib.tail rest))
        (entryNames (lib.attrByPath done { } config))
      else entryPaths (done ++ [ (lib.head rest) ]) (lib.tail rest);

    # A `null` set of entries, or any other value that is not a set, has
    # none.
    entryNames = value:
      if lib.isAttrs value
      then lib.attrNames value
      else [ ];

    # A package set prints as a name: walking it would evaluate every package.
    # A source, such as a flake input, prints as its path: walking it reads
    # attributes like `revCount`, which can fail outside `tryEval`'s reach.
    printable = value:
      if lib.isDerivation value
      then value
      else if lib.isAttrs value && value ? stdenv
      then {
        __pretty = _: "<package set>";
        val = null;
      }
      else if lib.isAttrs value && value ? outPath
      then {
        __pretty = _: toString value.outPath;
        val = null;
      }
      else if lib.isAttrs value
      then lib.mapAttrs (_: printable) value
      else if lib.isList value
      then map printable value
      else value;

    pretty = value:
      builtins.unsafeDiscardStringContext
        (lib.generators.toPretty { allowPrettyValues = true; } (printable value));

    # The project's value at a path, as an expression. `null` when the path
    # has no value, or the value fails to evaluate.
    valueText = path:
      let attempt = builtins.tryEval (pretty (lib.getAttrFromPath path config));
      in if lib.hasAttrByPath path config && attempt.success
         then attempt.value
         else null;

    # A raw value, such as a package set or a built project, keeps the
    # declared default, and so does a read-only option, which is a result
    # rather than configuration. Some results build through
    # import-from-derivation, and a failed build escapes `tryEval`.
    withValue = limit: name: path: doc:
      let text = valueText path;
      in if doc.type == "raw value" || doc.readOnly || text == null
         then doc
         else doc // { default = lib.literalExpression (limit name text); };

    # The path of the real option that a documented path sits under, the
    # shortest prefix that is one: `packages` for `packages.<name>.flags`,
    # `nixpkgs.shell` for `nixpkgs.shell.crossPlatforms`.
    ownerLoc = loc:
      let isOptionAt = length: lib.isOption (lib.attrByPath (lib.take length loc) null options);
          lengths = lib.filter isOptionAt (lib.range 1 (lib.length loc));
      in lib.take (lib.head (lengths ++ [ 0 ])) loc;

    projectFile = file: !(lib.hasPrefix root file);

    setByProject = option:
      lib.isOption option
      && option.highestPrio < (lib.mkDefault null).priority
      && lib.any projectFile option.files;

    # Whether a definition from the project names `rest`, the path below
    # the option. One behind mkIf or mkMerge goes unseen.
    writtenByProject = option: rest:
      lib.any
        (definition: projectFile definition.file && lib.hasAttrByPath rest definition.value)
        option.definitionsWithLocations;

    # The documented paths that others sit under, such as `nixpkgs.shell`
    # or `packages.<name>.components`.
    parents = lib.listToAttrs (lib.concatMap
      (doc: map (length: lib.nameValuePair (lib.showOption (lib.take length doc.loc)) true)
        (lib.range 1 (lib.length doc.loc - 1)))
      (lib.attrValues optionsDoc.optionsNix));

    # Every listed entry of one documented option, with whether the project
    # sets it.
    entriesOf = limit: name: doc:
      let ownerPath = ownerLoc doc.loc;

          owner = lib.attrByPath ownerPath null options;

          ownerSet = setByProject owner;

          # Below its owner, an entry is set when the project's definition
          # names it. Only a value the project set is evaluated: a default
          # can build through import-from-derivation, which `tryEval` cannot
          # stop.
          entry = path:
            let entryName = lib.showOption path;
                rest = lib.drop (lib.length ownerPath) path;
                set = ownerSet && (rest == [ ] || writtenByProject owner rest);
            in {
              name = entryName;
              doc = if set then withValue limit entryName path doc else doc;
              inherit set;
            };

      # A parent's values show on the entries below it.
      in if parents ? ${name}
         then [ { inherit name doc; set = false; } ]
         else if lib.elem placeholder doc.loc
         then [ { inherit name doc; set = false; } ]
              ++ lib.optionals ownerSet (map entry (entryPaths [ ] doc.loc))
         else [ (entry doc.loc) ];

    optionsFile = fileName: limit: keep:
      let entries = lib.concatLists (lib.mapAttrsToList (entriesOf limit) optionsDoc.optionsNix);
          kept = lib.filter keep entries;
          json = builtins.toJSON (lib.listToAttrs (map (entry: lib.nameValuePair entry.name entry.doc) kept));
      in builtins.toFile fileName (builtins.unsafeDiscardStringContext json);

    whole = name: text: text;

    cut = name: text:
      let lines = lib.splitString "\n" text;
          more = lib.length lines - valueLines;
      in if more > 0
         then lib.concatStringsSep "\n" (lib.take valueLines lines ++ [ "... ${toString more} more lines: man ${name}" ])
         else text;

    everything = _: true;

    projectSet = entry: entry.set;

    header = description: pkgs.writeText "nix-haskell-configuration-header.5" ''
      .TH "NIX\-HASKELL\-CONFIGURATION" "5" "" "" "nix-haskell"
      .SH NAME
      nix\-haskell\-configuration \- the configuration of ${toString config.name}
      .SH DESCRIPTION
      ${description} A default is the value that this project ends up with,
      or the declared default where that value cannot be printed. An option of
      a set of entries is listed once with the placeholder <name>, and once for
      each entry. man <option> prints a value that is cut here.
      .SH OPTIONS
    '';

    footer = pkgs.writeText "nix-haskell-configuration-footer.5" ''
      .SH "SEE ALSO"
      .BR man (1)
    '';

    page = fileName: optionsJSON: description: pkgs.runCommand fileName
      { nativeBuildInputs = [ pkgs.nixos-render-docs ]; }
      ''
        nixos-render-docs options manpage \
          --revision configured \
          --header ${header description} \
          --footer ${footer} \
          ${optionsJSON} \
          $out
      '';

    allPage = page "nix-haskell-configuration.5"
      (optionsFile "options.json" cut everything)
      "Every nix\\-haskell option.";

    setPage = page "nix-haskell-configuration-set.5"
      (optionsFile "options-set.json" cut projectSet)
      "The nix\\-haskell options that this project sets.";

    wholeOptions = optionsFile "options-whole.json" whole everything;

    placeholder = "<name>";

    valueLines = 40;

in pkgs.writeShellApplication {
  name = "man";
  runtimeInputs = [ pkgs.jq pkgs.less ];
  runtimeEnv = {
    MAN = "${pkgs.man}/bin/man";
    PAGE = allPage;
    SET_PAGE = setPage;
    OPTIONS_FILE = wholeOptions;
  };
  # The jq program names its variables inside single quotes.
  excludeShellChecks = [ "SC2016" ];
  text = builtins.readFile ./man.sh;
}
