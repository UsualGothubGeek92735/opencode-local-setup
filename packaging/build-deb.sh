#!/usr/bin/env bash
# Build a Debian package for opencode-local-setup.
#
#   ./packaging/build-deb.sh            # version from the script
#   ./packaging/build-deb.sh 0.2.1      # explicit version
#
# Result: dist/opencode-local-setup_<version>_all.deb
# Install: sudo apt install ./dist/opencode-local-setup_<version>_all.deb
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT/opencode-local-setup.py"
PKG="opencode-local-setup"

if [[ ! -f "$SCRIPT" ]]; then
  echo "error: $SCRIPT not found" >&2
  exit 1
fi

VERSION="${1:-$(sed -n 's/^VERSION = "\([^"]*\)".*/\1/p' "$SCRIPT" | head -n1)}"
VERSION="${VERSION:-0.0.0}"
ARCH="all"

for tool in dpkg-deb; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: $tool is required (install dpkg-dev / use Debian or Ubuntu)" >&2
    exit 1
  fi
done

WORK="$ROOT/dist/deb/${PKG}_${VERSION}_${ARCH}"
OUT="$ROOT/dist/${PKG}_${VERSION}_${ARCH}.deb"

rm -rf "$WORK"
mkdir -p "$WORK/DEBIAN" \
         "$WORK/usr/bin" \
         "$WORK/usr/share/doc/$PKG"

install -m 0755 "$SCRIPT" "$WORK/usr/bin/$PKG"
install -m 0644 "$ROOT/README.md" "$WORK/usr/share/doc/$PKG/README.md"
mkdir -p "$WORK/usr/share/icons/hicolor/scalable/apps" "$WORK/usr/share/pixmaps"
install -m 0644 "$ROOT/assets/icon.svg" \
  "$WORK/usr/share/icons/hicolor/scalable/apps/$PKG.svg"
install -m 0644 "$ROOT/assets/icon.png" "$WORK/usr/share/pixmaps/$PKG.png"

# script.update: update from the latest GitHub release, for every install type.
cat > "$WORK/usr/bin/script.update" <<'EOF'
#!/bin/sh
# Update opencode-local-setup from the latest GitHub release.
set -e
PROG=/usr/bin/opencode-local-setup
REPO=UsualGothubGeek92735/opencode-local-setup
if command -v dpkg >/dev/null 2>&1 && dpkg -s opencode-local-setup >/dev/null 2>&1; then
  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT
  URL=$(python3 - "$REPO" <<'PY'
import json, sys, urllib.request
repo = sys.argv[1]
req = urllib.request.Request(
    "https://api.github.com/repos/%s/releases/latest" % repo,
    headers={"User-Agent": "opencode-local-setup"})
rel = json.load(urllib.request.urlopen(req, timeout=15))
for asset in rel.get("assets", []):
    if asset.get("name", "").endswith("_all.deb"):
        print(asset["browser_download_url"])
        break
PY
)
  if [ -n "$URL" ]; then
    echo "Downloading the newest package ..."
    python3 - "$URL" "$TMP/opencode-local-setup.deb" <<'PY'
import sys, urllib.request
urllib.request.urlretrieve(sys.argv[1], sys.argv[2])
PY
    sudo apt install -y "$TMP/opencode-local-setup.deb"
    exit $?
  fi
fi
exec "$PROG" --update "$@"
EOF
chmod 0755 "$WORK/usr/bin/script.update"

SIZE="$(du -sk "$WORK" | cut -f1)"
cat > "$WORK/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Depends: python3 (>= 3.7)
Installed-Size: $SIZE
Maintainer: opencode-local-setup contributors
Homepage: https://github.com/UsualGothubGeek92735/opencode-local-setup
Description: Configure OpenCode and Cursor to use local or cloud AI models
 Detects hardware, picks a model that fits, tunes Ollama, writes OpenCode
 and Cursor configuration, and proves the model can run a real shell
 command. Works on Windows 11, Linux and macOS. Includes a stdio MCP
 server so Cursor's agent can use the same run and file tools.
EOF

mkdir -p "$ROOT/dist"
if dpkg-deb --help 2>&1 | grep -q -- --root-owner-group; then
  dpkg-deb --root-owner-group --build "$WORK" "$OUT"
else
  dpkg-deb --build "$WORK" "$OUT"
fi

echo
echo "Built: $OUT"
echo "Install: sudo apt install \"$OUT\""
echo "Remove : sudo apt remove $PKG"
