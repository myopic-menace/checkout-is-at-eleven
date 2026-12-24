#!/bin/bash
# Builds build/CheckoutIsAtEleven-<version>-Linux.zip. Needs Godot 4.8 with its Linux export template.
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=$(sed -n 's/^config\/version="\(.*\)"/\1/p' game/project.godot)
grep -q "const VERSION := \"$VERSION\"" game/game.gd || { echo "game.gd and project.godot disagree on the version"; exit 1; }
[ -f "docs/changelog/$VERSION.md" ] || { echo "docs/changelog/$VERSION.md is missing"; exit 1; }
mkdir -p build
rm -rf build/CheckoutIsAtEleven "build/CheckoutIsAtEleven-$VERSION-Linux.zip"
mkdir -p build/CheckoutIsAtEleven
godot --headless --path game --import
godot --headless --path game --export-release Linux ../build/CheckoutIsAtEleven/CheckoutIsAtEleven.x86_64
[ -s build/CheckoutIsAtEleven/CheckoutIsAtEleven.x86_64 ]
godot --headless --path game -s res://tests/licenses.gd -- "$PWD/build/CheckoutIsAtEleven/LICENSES.txt"
sed "s/{VERSION}/$VERSION/" release/README.txt > build/CheckoutIsAtEleven/README.txt
cp release/install-checkout-is-at-eleven.sh build/CheckoutIsAtEleven/
cp -r release/steam-art build/CheckoutIsAtEleven/steam-art
chmod +x build/CheckoutIsAtEleven/CheckoutIsAtEleven.x86_64 build/CheckoutIsAtEleven/install-checkout-is-at-eleven.sh
(cd build && python3 - "CheckoutIsAtEleven-$VERSION-Linux.zip" <<'PY'
import os, sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk("CheckoutIsAtEleven"):
        for f in sorted(files):
            z.write(os.path.join(root, f))
PY
)
echo "build/CheckoutIsAtEleven-$VERSION-Linux.zip"
