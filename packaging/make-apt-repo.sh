#!/usr/bin/env bash
# Build a small local apt repository from dist/*.deb.
#
#   ./packaging/make-apt-repo.sh            # repo in dist/apt
#   ./packaging/make-apt-repo.sh /srv/apt   # custom location
#
# Then (once):
#   sudo cp dist/apt/sources.list /etc/apt/sources.list.d/opencode-local-setup.list
#   sudo apt update
#   sudo apt install opencode-local-setup
#
# To update later, rebuild a newer .deb + repo, then:
#   sudo apt update && sudo apt upgrade opencode-local-setup
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="${1:-$ROOT/dist/apt}"
POOL="$REPO/pool/main"
PKG="opencode-local-setup"

for tool in dpkg-deb sha256sum gzip; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: $tool is required" >&2
    exit 1
  fi
done

shopt -s nullglob
DEBS=("$ROOT"/dist/*.deb)
if ((${#DEBS[@]} == 0)); then
  echo "error: no .deb found - run ./packaging/build-deb.sh first" >&2
  exit 1
fi

mkdir -p "$POOL"
cp -f "${DEBS[@]}" "$POOL/"
cd "$REPO"

: > Packages
for deb in pool/main/*.deb; do
  base="$(basename "$deb")"
  {
    dpkg-deb -f "$deb"
    echo "Filename: pool/main/$base"
    echo "Size: $(stat -c%s "$deb")"
    echo "SHA256: $(sha256sum "$deb" | cut -d' ' -f1)"
    echo
  } >> Packages
done
gzip -9 -c Packages > Packages.gz

{
  echo "Origin: $PKG"
  echo "Label: $PKG"
  echo "Suite: stable"
  echo "Codename: stable"
  echo "Architectures: all"
  echo "Components:"
  echo "Description: Local apt repository for $PKG"
  echo "Date: $(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S UTC')"
  echo "MD5Sum:"
  for f in Packages Packages.gz; do
    printf ' %s %16s %s\n' "$(md5sum "$f" | cut -d' ' -f1)" "$(stat -c%s "$f")" "$f"
  done
  echo "SHA256:"
  for f in Packages Packages.gz; do
    printf ' %s %16s %s\n' "$(sha256sum "$f" | cut -d' ' -f1)" "$(stat -c%s "$f")" "$f"
  done
} > Release

echo "deb [trusted=yes] file:$REPO ./" > sources.list

echo
echo "Apt repository: $REPO"
echo "Install it once:"
echo "  sudo cp \"$REPO/sources.list\" /etc/apt/sources.list.d/$PKG.list"
echo "  sudo apt update"
echo "  sudo apt install $PKG"
echo "Update later:"
echo "  sudo apt update && sudo apt upgrade $PKG"
