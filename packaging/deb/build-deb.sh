#!/usr/bin/env bash
# Build ibus-mozkey .deb from a Bazel-produced mozc.zip.
#
# Usage:
#   ./packaging/deb/build-deb.sh [MOZC_ZIP] [OUTPUT_DIR] [VERSION]
#     MOZC_ZIP    default: ./dist/mozc.zip
#     OUTPUT_DIR  default: ./dist
#     VERSION     default: 1.2.0-1
#
# The zip already contains the final install layout (usr/lib/mozkey/...,
# usr/share/ibus/component/mozkey.xml, ...), so this script only unpacks
# it into the package root and adds the Debian metadata.
set -euo pipefail

MOZC_ZIP="${1:-./dist/mozc.zip}"
OUTPUT_DIR="${2:-./dist}"
VERSION="${3:-1.2.0-1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

[ -f "$MOZC_ZIP" ] || { echo "mozc.zip not found: $MOZC_ZIP" >&2; exit 1; }

PKG_ROOT="$(mktemp -d)"
trap 'rm -rf "$PKG_ROOT"' EXIT

unzip -q "$MOZC_ZIP" -d "$PKG_ROOT"

# Sanity-check the expected layout so a changed upstream package fails
# loudly instead of shipping an empty .deb.
test -x "$PKG_ROOT/usr/lib/mozkey/mozc_server"
test -x "$PKG_ROOT/usr/lib/ibus-mozkey/ibus-engine-mozkey"
test -f "$PKG_ROOT/usr/share/ibus/component/mozkey.xml"

# Normalise directory permissions: the zip may carry restrictive modes
# from the build environment, and installed directories must be 755.
find "$PKG_ROOT" -type d -exec chmod 755 {} +

chmod 755 "$PKG_ROOT/usr/lib/mozkey/mozc_server" \
          "$PKG_ROOT/usr/lib/mozkey/mozc_tool" \
          "$PKG_ROOT/usr/lib/mozkey/mozc_renderer" \
          "$PKG_ROOT/usr/lib/ibus-mozkey/ibus-engine-mozkey"

mkdir -p "$PKG_ROOT/DEBIAN"
sed "s/^Version:.*/Version: ${VERSION}/" "$SCRIPT_DIR/control" \
  > "$PKG_ROOT/DEBIAN/control"
# mktemp -d creates the package root with mode 700, which dpkg-deb
# rejects for the control directory; normalise both.
chmod 755 "$PKG_ROOT" "$PKG_ROOT/DEBIAN"
chmod 644 "$PKG_ROOT/DEBIAN/control"

mkdir -p "$OUTPUT_DIR"
dpkg-deb --build --root-owner-group "$PKG_ROOT" \
  "$OUTPUT_DIR/ibus-mozkey_${VERSION}_amd64.deb"
echo "[mozkey-linux] Built $OUTPUT_DIR/ibus-mozkey_${VERSION}_amd64.deb"
