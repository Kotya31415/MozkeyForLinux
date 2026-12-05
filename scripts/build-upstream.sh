#!/usr/bin/env bash
# Build Mozkey (koyasi777/mozkey) for Linux and produce mozc.zip.
#
# This mirrors upstream's own Linux CI (.github/workflows/linux.yaml in
# koyasi777/mozkey): prepare the daily dictionary with PowerShell, install
# the IBus / Qt6 development packages, then run the Bazel package build.
#
# Usage:
#   ./scripts/build-upstream.sh [MOZKEY_REF] [OUTPUT_DIR]
#     MOZKEY_REF  git tag/branch/commit of koyasi777/mozkey (default: v1.2.0)
#     OUTPUT_DIR  where mozc.zip is copied (default: ./dist)
#
# Requirements (Debian/Ubuntu): git, pwsh (PowerShell), python3, bazelisk,
# libibus-1.0-dev, qt6-base-dev. On Fedora, install the equivalents and run
# with SKIP_APT=1.
set -euo pipefail

MOZKEY_REF="${1:-v1.2.0}"
OUTPUT_DIR="${2:-./dist}"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "[mozkey-linux] Cloning koyasi777/mozkey @ ${MOZKEY_REF}"
git clone --depth 1 --branch "$MOZKEY_REF" \
  https://github.com/koyasi777/mozkey.git "$WORK_DIR/mozkey"
cd "$WORK_DIR/mozkey"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PATCH_DIR="$SCRIPT_DIR/../patches"
if [ -d "$PATCH_DIR" ]; then
  for p in "$PATCH_DIR"/*.patch; do
    [ -e "$p" ] || continue
    echo "[mozkey-linux] Applying patch: $(basename "$p")"
    git apply "$p"
  done
fi

echo "[mozkey-linux] Preparing daily dictionary (upstream CI step)"
pwsh -NoProfile -Command './tools/dictionary/prepare_daily_dictionary.ps1'

if [ "${SKIP_APT:-0}" != "1" ]; then
  echo "[mozkey-linux] Installing build dependencies"
  sudo apt-get update
  sudo apt-get install -y libibus-1.0-dev qt6-base-dev
fi

# Unset the Android NDK setting to skip the unnecessary configuration
# (same as upstream CI).
export ANDROID_NDK_HOME=""

echo "[mozkey-linux] Building package (bazelisk)"
cd src
bazelisk build package --config release_build

mkdir -p "$OUTPUT_DIR"
cp bazel-bin/unix/mozc.zip "$OUTPUT_DIR/"
echo "[mozkey-linux] Done: $OUTPUT_DIR/mozc.zip"
unzip -l "$OUTPUT_DIR/mozc.zip"
