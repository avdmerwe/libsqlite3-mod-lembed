#!/usr/bin/env bash
# Build the libsqlite3-mod-lembed Debian package.
#
# Run from the repo root. The working tree is the fork itself (upstream
# sqlite-lembed source at v0.0.1-alpha.8 plus this repo's debian/
# packaging on top).
#
# Steps:
#   1. Initialise the vendor/llama.cpp git submodule (recursively).
#   2. Run scripts/vendor.sh to drop the SQLite amalgamation into
#      vendor/sqlite/ as the upstream CMakeLists.txt expects.
#   3. dpkg-buildpackage -us -uc -b
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

if [ ! -f vendor/llama.cpp/CMakeLists.txt ]; then
    git submodule update --init --recursive
fi

if [ ! -f vendor/sqlite/sqlite3ext.h ]; then
    bash scripts/vendor.sh
fi

# Wipe any previous build artefacts so dpkg-buildpackage starts clean.
rm -rf dist

dpkg-buildpackage -us -uc -b

echo
echo "Built artefacts (in $(dirname "$HERE")):"
ls -1 "$(dirname "$HERE")"/libsqlite3-mod-lembed_*.deb \
      "$(dirname "$HERE")"/libsqlite3-mod-lembed_*.changes \
      "$(dirname "$HERE")"/libsqlite3-mod-lembed_*.buildinfo 2>/dev/null || true
