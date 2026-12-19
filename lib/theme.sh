# Picks the theme a script works on. Source it, then call: pick_theme "$@"
#
# It takes "--theme <name>" out of the arguments and sets:
#   theme_file   themes/bulkhead-<name>-color-theme.json, Signal's when no name is given
#   theme_name   the name in that file, such as "Bulkhead Signal"
#   rest         the other arguments. macOS's bash 3.2 calls an empty array
#                unset, so read it as ${rest[@]+"${rest[@]}"}
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

pick_theme() {
  local name="signal"
  rest=()
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "--theme" ]]; then
      [[ $# -ge 2 ]] || { echo "--theme needs a name, such as signal." >&2; exit 1; }
      name="$2"
      shift 2
    else
      rest+=("$1")
      shift
    fi
  done

  theme_file="$repo/themes/bulkhead-$name-color-theme.json"
  if [[ ! -f "$theme_file" ]]; then
    echo "No theme called $name. The themes are:" >&2
    ls "$repo/themes" | sed -n 's/^bulkhead-\(.*\)-color-theme\.json$/  \1/p' >&2
    exit 1
  fi
  theme_name="$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["name"])' "$theme_file")"
}

# Prints the colors under the given keys, comma-separated, as hex. Stops with
# a reason if the theme lacks one.
theme_colors() {
  python3 -I - "$theme_file" "$@" <<'EOF'
import json, sys

colors, keys = json.load(open(sys.argv[1]))["colors"], sys.argv[2:]
missing = [key for key in keys if key not in colors]
if missing:
    sys.exit(f"The theme file has no {', '.join(missing)}")
print(",".join(colors[key] for key in keys))
EOF
}
