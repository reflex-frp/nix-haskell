# Whether a package's own fields build it content-addressed: its
# `contentAddressed`, and when that is `null`, its `fine-grained.enable`.
# `null` means the package states nothing, and the scope decides.
#
# Example:
#
#   stated = import ./stated.nix;
#
#   stated { contentAddressed = false; fine-grained.enable = true; }
#   => false
#
#   stated { contentAddressed = null; fine-grained.enable = true; }
#   => true
#
#   stated { contentAddressed = null; fine-grained.enable = null; }
#   => null
tweaks:

if tweaks.contentAddressed != null
then tweaks.contentAddressed
else tweaks.fine-grained.enable
