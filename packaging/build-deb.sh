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
