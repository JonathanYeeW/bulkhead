#!/usr/bin/env bash
# Give Terminal.app a Bulkhead theme's colors, taken from the VS Code theme so
# there is one palette. The profile starts as a copy of your current default, so
# your font, size and window settings stay as they are.
#
#   ./install-terminal.sh            build the profile, import it, make it the default
#   ./install-terminal.sh --build F  only write the profile to file F
#   Add --theme <name> for a theme other than Signal.
set -euo pipefail

source "$(dirname "$0")/lib/theme.sh"
pick_theme "$@"
profile_name="$theme_name"
build="$(mktemp -d)"
trap 'rm -rf "$build"' EXIT

out="$build/$profile_name.terminal"
case "${#rest[@]} ${rest[0]:-}" in
  "0 ") ;;
  "2 --build") out="${rest[1]}" ;;
  *) echo "Usage: $0 [--theme <name>] [--build <file>]" >&2; exit 1 ;;
esac

osascript -l JavaScript - "$theme_file" "$out" "$profile_name" >/dev/null <<'EOF'
ObjC.import("Foundation");
ObjC.import("AppKit");

function run(argv) {
  const [themePath, outPath, profileName] = argv;
  const text = $.NSString.stringWithContentsOfFileEncodingError(themePath, $.NSUTF8StringEncoding, null);
  const colors = JSON.parse(text.js).colors;

  const hex = (value) => {
    const n = value.replace("#", "");
    return [0, 2, 4, 6].map((i) => (i < n.length ? parseInt(n.slice(i, i + 2), 16) / 255 : 1));
  };
  // Terminal draws selection as a solid color, so lay the theme's translucent
  // selection over the background.
  const over = (top, bottom) => {
    const [r, g, b, a] = hex(top);
    const [br, bg, bb] = hex(bottom);
    return [r * a + br * (1 - a), g * a + bg * (1 - a), b * a + bb * (1 - a), 1];
  };

  const roles = {
    BackgroundColor: hex(colors["terminal.background"]),
    TextColor: hex(colors["terminal.foreground"]),
    TextBoldColor: hex(colors["terminal.ansiBrightWhite"]),
    CursorColor: hex(colors["terminalCursor.foreground"]),
    SelectionColor: over(colors["terminal.selectionBackground"], colors["terminal.background"]),
  };
  for (const name of ["Black", "Red", "Green", "Yellow", "Blue", "Magenta", "Cyan", "White"]) {
    roles[`ANSI${name}Color`] = hex(colors[`terminal.ansi${name}`]);
    roles[`ANSIBright${name}Color`] = hex(colors[`terminal.ansiBright${name}`]);
  }

  const prefs = $.NSUserDefaults.alloc.init.persistentDomainForName("com.apple.Terminal");
  // A Mac where Terminal's settings were never changed may have no stored profiles.
  const stored = prefs.isNil() ? null : prefs.objectForKey("Window Settings");
  const current = !stored || stored.isNil() ? null : stored.objectForKey(prefs.objectForKey("Default Window Settings"));
  const profile = !current || current.isNil() ? $.NSMutableDictionary.dictionary : $.NSMutableDictionary.dictionaryWithDictionary(current);

  for (const [key, [r, g, b, a]] of Object.entries(roles)) {
    const color = $.NSColor.colorWithSRGBRedGreenBlueAlpha(r, g, b, a);
    profile.setObjectForKey($.NSKeyedArchiver.archivedDataWithRootObjectRequiringSecureCodingError(color, false, null), key);
  }
  profile.setObjectForKey($(profileName), "name");
  profile.setObjectForKey($("Window Settings"), "type");
  profile.setObjectForKey($("2.07"), "ProfileCurrentVersion");
  profile.removeObjectForKey("BackgroundBlur");

  if (!profile.writeToFileAtomically($(outPath), true)) throw new Error(`Can't write ${outPath}`);
}
EOF

if [[ "${rest[0]:-}" == "--build" ]]; then
  echo "Wrote $out"
  exit 0
fi

# Terminal won't update a profile by importing one of the same name; it adds
# "<name> 1" instead. So import under a temporary name, move everything onto it,
# then drop the old profile and take its name. Importing also opens a window,
# which is closed by its id so that no other window is touched.
temp_name="$profile_name (new)"
import="$build/$temp_name.terminal"
cp "$out" "$import"
plutil -replace name -string "$temp_name" "$import"

previous="$(osascript -e 'tell application "Terminal" to return name of default settings')"
osascript - "$temp_name" >/dev/null <<'EOF'
on run {tempName}
  tell application "Terminal"
    if exists settings set tempName then delete settings set tempName
  end tell
end run
EOF

cat > "$build/window-ids.applescript" <<'EOF'
tell application "Terminal"
  set AppleScript's text item delimiters to ","
  return (id of windows) as string
end tell
EOF
windows_before="$(osascript "$build/window-ids.applescript")"

cat > "$build/import-done.applescript" <<'EOF'
on run {tempName, idList}
  set AppleScript's text item delimiters to ","
  set beforeIds to text items of idList
  tell application "Terminal"
    if not (exists settings set tempName) then return "false"
    repeat with w in windows
      if beforeIds does not contain ((id of w) as string) then return "true"
    end repeat
  end tell
  return "false"
end run
EOF

open -a Terminal "$import"
for _ in 1 2 3 4 5 6 7 8 9 10; do
  sleep 1
  [[ "$(osascript "$build/import-done.applescript" "$temp_name" "$windows_before")" == "true" ]] && break
done

osascript - "$profile_name" "$temp_name" "$windows_before" >/dev/null <<'EOF'
on run {finalName, tempName, idList}
  set AppleScript's text item delimiters to ","
  set beforeIds to text items of idList
  tell application "Terminal"
    set newSet to settings set tempName
    set importWindows to {}
    repeat with w in windows
      if beforeIds does not contain ((id of w) as string) then set end of importWindows to id of w
    end repeat
    set default settings to newSet
    set startup settings to newSet
    repeat with w in windows
      repeat with t in tabs of w
        set current settings of t to newSet
      end repeat
    end repeat
    repeat with windowId in importWindows
      close window id windowId
    end repeat
    if exists settings set finalName then delete settings set finalName
    set name of settings set tempName to finalName
    -- Each tab holds its own copy of the profile, under the name it had when set.
    repeat with w in windows
      repeat with t in tabs of w
        set current settings of t to settings set finalName
      end repeat
    end repeat
  end tell
end run
EOF

echo "Terminal now uses $profile_name, and new windows will too."
if [[ "$previous" != "$profile_name" ]]; then
  echo "To go back: Terminal > Settings > Profiles, pick $previous, click Default."
fi
