#!/usr/bin/env bash
# Build a .vsix from this repo and install it into VS Code.
#
# VS Code only keeps extensions it installed itself; a folder or symlink placed
# in ~/.vscode/extensions by hand is marked removed on the next launch. So every
# install and every update goes through `code --install-extension`.
#
#   ./install.sh            build it and install it
#   ./install.sh --build D  only write the .vsix to folder D
#
# Then run "Developer: Reload Window" in VS Code.
set -euo pipefail

case "$# ${1:-}" in
  "0 "|"2 --build") ;;
  *) echo "Usage: $0 [--build <folder>]" >&2; exit 1 ;;
esac

repo="$(cd "$(dirname "$0")" && pwd)"
build="$(mktemp -d)"
trap 'rm -rf "$build"' EXIT

code_cli="$(command -v code || true)"
if [[ -z "$code_cli" ]]; then
  code_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
fi
if [[ ! -x "$code_cli" && "${1:-}" != "--build" ]]; then
  echo "Can't find the VS Code command line tool." >&2
  exit 1
fi

vsix="$(python3 -I - "$repo" "$build" <<'EOF'
import json, sys, zipfile
from pathlib import Path
from xml.sax.saxutils import escape

repo, build = Path(sys.argv[1]), Path(sys.argv[2])
pkg = json.loads((repo / "package.json").read_text())
name, version, publisher = pkg["name"], pkg["version"], pkg["publisher"]

def xml(value):
    return escape(value, {'"': "&quot;"})

content_types = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json"/>
  <Default Extension=".md" ContentType="text/markdown"/>
  <Default Extension=".txt" ContentType="text/plain"/>
  <Default Extension=".vsixmanifest" ContentType="text/xml"/>
</Types>
"""

manifest = f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="{xml(name)}" Version="{xml(version)}" Publisher="{xml(publisher)}"/>
    <DisplayName>{xml(pkg["displayName"])}</DisplayName>
    <Description xml:space="preserve">{xml(pkg["description"])}</Description>
    <Categories>Themes</Categories>
    <Properties>
      <Property Id="Microsoft.VisualStudio.Code.Engine" Value="{xml(pkg["engines"]["vscode"])}"/>
    </Properties>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
  </Assets>
</PackageManifest>
"""

out = build / f"{name}-{version}.vsix"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("[Content_Types].xml", content_types)
    z.writestr("extension.vsixmanifest", manifest)
    for rel in ["package.json", "README.md", *sorted(str(p.relative_to(repo)) for p in (repo / "themes").glob("*.json"))]:
        z.write(repo / rel, f"extension/{rel}")
    for rel in ["LICENSE", "NOTICE"]:
        z.write(repo / rel, f"extension/{rel}.txt")
print(out)
EOF
)"

if [[ "${1:-}" == "--build" ]]; then
  mkdir -p "$2"
  cp "$vsix" "$2/"
  echo "Wrote $2/$(basename "$vsix")"
  exit 0
fi

"$code_cli" --install-extension "$vsix" --force
echo "Installed. In VS Code, run Developer: Reload Window."
