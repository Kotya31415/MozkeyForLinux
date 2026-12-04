#!/usr/bin/env bash
# Build ibus-mozkey .rpm from a Bazel-produced mozc.zip (run on Fedora,
# or in a Fedora container).
#
# Usage:
#   ./scripts/build-rpm.sh [MOZC_ZIP] [OUTPUT_DIR] [VERSION]
#     MOZC_ZIP    default: ./dist/mozc.zip
#     OUTPUT_DIR  default: ./dist
#     VERSION     default: 1.2.0
set -euo pipefail

MOZC_ZIP="${1:-./dist/mozc.zip}"
OUTPUT_DIR="${2:-./dist}"
VERSION="${3:-1.2.0}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[ -f "$MOZC_ZIP" ] || { echo "mozc.zip not found: $MOZC_ZIP" >&2; exit 1; }

TOPDIR="$(mktemp -d)"
trap 'rm -rf "$TOPDIR"' EXIT
mkdir -p "$TOPDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
cp "$MOZC_ZIP" "$TOPDIR/SOURCES/mozc.zip"

rpmbuild -bb \
  --define "_topdir $TOPDIR" \
  --define "mozkey_version $VERSION" \
  "$REPO_ROOT/packaging/rpm/ibus-mozkey.spec"

mkdir -p "$OUTPUT_DIR"
cp "$TOPDIR"/RPMS/*/*.rpm "$OUTPUT_DIR/"
echo "[mozkey-linux] Built RPM(s) in $OUTPUT_DIR/"
ls -l "$OUTPUT_DIR"/*.rpm
