# The manual of a project's configuration. Without an argument it opens the
# page of every option, with --set the page of the options that the project
# sets. With an option's name, or a prefix of names, it prints those options
# with their whole values, which the pages cut.
#
# PAGE and SET_PAGE are the two pages, OPTIONS_FILE the options with whole
# values, and MAN the man program.
#
# Example:
#   man
#   => the page of every option
#   man --set
#   => the page of the options that the project sets
#   man packages.reflex-dom
#   => every entry under packages.reflex-dom, with its whole value

usage="usage: man [--set | <option or option prefix>]"

show() {
  jq --raw-output --arg name "$1" '
    def indent($spaces): split("\n") | map($spaces + .) | join("\n");
    to_entries
    | map(select(.key == $name or (.key | startswith($name + "."))))
    | if length == 0 then error("no option has the name \($name) or is under it") else . end
    | .[]
    | [ .key,
        ((.value.description // "") | indent("    ")),
        "",
        "    Type: \(.value.type)\(if .value.readOnly then " (read only)" else "" end)",
        "",
        "    Value:",
        ((.value.default.text // "(none)") | indent("        ")),
        "",
        "    Declared by: \(.value.declarations | map(.name) | join(", "))",
        ""
      ]
    | join("\n")
  ' "$OPTIONS_FILE"
}

case $# in
  0)
    exec "$MAN" "$PAGE"
    ;;
  1)
    ;;
  *)
    echo "$usage" >&2
    exit 2
    ;;
esac

if [ "$1" = --set ]; then
  exec "$MAN" "$SET_PAGE"
fi

if [ -t 1 ]; then
  show "$1" | "${PAGER:-less}"
else
  show "$1"
fi
