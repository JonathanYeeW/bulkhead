#!/usr/bin/env bash
# Copy a Bulkhead theme's colors for Slack, taken from the VS Code theme so
# there is one palette. Slack has no file to install: you paste them into its
# settings yourself.
#
#   ./install-slack.sh            copy the theme data, and say where to paste it
#   ./install-slack.sh --print    only print it
#   Add --theme <name> for a theme other than Signal.
set -euo pipefail

source "$(dirname "$0")/lib/theme.sh"
pick_theme "$@"
case "${#rest[@]} ${rest[0]:-}" in
  "0 "|"1 --print") ;;
  *) echo "Usage: $0 [--theme <name>] [--print]" >&2; exit 1 ;;
esac

# Slack's four-color format: system navigation, selected items, presence,
# notifications.
data="$(theme_colors \
  sideBar.background \
  button.background \
  terminal.ansiBrightGreen \
  errorForeground)"

if [[ "${rest[0]:-}" == "--print" ]]; then
  echo "$data"
  exit 0
fi

printf '%s' "$data" | pbcopy
echo "Copied: $data"
echo "In Slack, open Preferences > Appearance. Under Custom theme pick Import, and paste."
