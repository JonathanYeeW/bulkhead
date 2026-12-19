#!/usr/bin/env bash
# Copy a Bulkhead theme's colors for Linear, taken from the VS Code theme so
# there is one palette. Linear has no file to install: you paste them into its
# settings yourself.
#
#   ./install-linear.sh            copy the theme data, and say where to paste it
#   ./install-linear.sh --print    only print it
#   Add --theme <name> for a theme other than Signal.
set -euo pipefail

source "$(dirname "$0")/lib/theme.sh"
pick_theme "$@"
case "${#rest[@]} ${rest[0]:-}" in
  "0 "|"1 --print") ;;
  *) echo "Usage: $0 [--theme <name>] [--print]" >&2; exit 1 ;;
esac

# Linear's six-color format: background, text, sidebar background, sidebar text,
# accent, text on the accent. Linear works the text colors out itself and reads
# only the two backgrounds and the accent.
data="$(theme_colors \
  editor.background editor.foreground \
  sideBar.background sideBar.foreground \
  focusBorder button.foreground)"

if [[ "${rest[0]:-}" == "--print" ]]; then
  echo "$data"
  exit 0
fi

printf '%s' "$data" | pbcopy
echo "Copied: $data"
echo "In Linear, open Settings > Preferences and set the interface theme to Custom."
echo "Under Custom themes pick Import theme, paste, and name it $theme_name."
