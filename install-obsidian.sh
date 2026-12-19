#!/usr/bin/env bash
# Give an Obsidian vault a Bulkhead theme's colors, taken from the VS Code
# theme so there is one palette. It writes only that theme's folder, such as
# .obsidian/themes/Bulkhead Signal. You pick the theme in Obsidian.
#
#   ./install-obsidian.sh ~/path/to/vault [another vault ...]
#   Add --theme <name> for a theme other than Signal.
set -euo pipefail

source "$(dirname "$0")/lib/theme.sh"
pick_theme "$@"

if [[ ${#rest[@]} -eq 0 ]]; then
  echo "Usage: $0 <vault folder> [another vault folder ...]" >&2
  exit 1
fi
for vault in "${rest[@]}"; do
  if [[ ! -d "$vault/.obsidian" ]]; then
    echo "Not an Obsidian vault, there's no .obsidian folder in it: $vault" >&2
    echo "Nothing was installed." >&2
    exit 1
  fi
done

build="$(mktemp -d)"
trap 'rm -rf "$build"' EXIT

python3 -I - "$repo" "$theme_file" "$build" <<'EOF'
import colorsys, json, pathlib, re, sys

repo, theme_file, build = (pathlib.Path(arg) for arg in sys.argv[1:])
theme = json.loads(theme_file.read_text())
name = theme["name"]
tokens = {
    rule["name"]: rule["settings"]["foreground"]
    for rule in theme["tokenColors"]
    if rule.get("name") and rule["settings"].get("foreground")
}

def fill(match):
    key, _, form = match.group(1).partition("|")
    source = theme["colors"]
    if key.startswith("token:"):
        source, key = tokens, key[len("token:"):]
    if key not in source:
        sys.exit(f"The theme file has no color for {match.group(1)}")
    color = source[key]
    if not form:
        return color
    r, g, b = (int(color[i : i + 2], 16) for i in (1, 3, 5))
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    forms = {"rgb": f"{r}, {g}, {b}", "h": f"{h * 360:.1f}", "s": f"{s * 100:.1f}%", "l": f"{l * 100:.1f}%"}
    if form not in forms:
        sys.exit(f"Unknown color form in {match.group(1)}")
    return forms[form]

css = (repo / "obsidian/theme.css").read_text()
header_end = css.index("*/") + 2
css = f"/* {name}, written by install-obsidian.sh. Edit the bulkhead repository instead. */" + re.sub(
    r"\{\{([^}]+)\}\}", fill, css[header_end:]
)
version = json.loads((repo / "package.json").read_text())["version"]
(build / "theme.css").write_text(css)
(build / "manifest.json").write_text(
    json.dumps({"name": name, "version": version, "minAppVersion": "1.0.0", "author": "Jonathan Yee"}, indent=2) + "\n"
)
EOF

for vault in "${rest[@]}"; do
  dest="$vault/.obsidian/themes/$theme_name"
  mkdir -p "$dest"
  cp "$build/theme.css" "$build/manifest.json" "$dest/"
  echo "Installed in $vault"
done
echo "In Obsidian, open Settings > Appearance and pick $theme_name under Themes."
