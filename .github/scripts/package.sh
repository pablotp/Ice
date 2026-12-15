#!/usr/bin/env bash
#
# Packages <dir>/Ice.app as Ice-<version>.zip and Ice-<version>.dmg (with an
# Applications link), writes SHA256SUMS.txt, and checks that the disk image
# mounts and holds a valid app.
#
# Usage: package.sh <dir> <version>

set -euo pipefail

dir="${1:?usage: package.sh <dir> <version>}"
version="${2:?usage: package.sh <dir> <version>}"

cd "$dir"
rm -rf dmg "Ice-$version.zip" "Ice-$version.dmg" SHA256SUMS.txt

ditto -c -k --sequesterRsrc --keepParent Ice.app "Ice-$version.zip"

mkdir dmg
ditto Ice.app dmg/Ice.app
ln -s /Applications dmg/Applications
hdiutil create -volname Ice -srcfolder dmg -fs HFS+ -format UDZO -ov "Ice-$version.dmg"
rm -rf dmg

# Mount the image and check the app inside it.
mount_point="$(mktemp -d)"
hdiutil attach "Ice-$version.dmg" -nobrowse -readonly -mountpoint "$mount_point" > /dev/null
trap 'hdiutil detach "$mount_point" -quiet || true' EXIT
codesign --verify --deep --strict "$mount_point/Ice.app"
[[ -L "$mount_point/Applications" ]]
shown_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$mount_point/Ice.app/Contents/Info.plist")"
hdiutil detach "$mount_point" -quiet
trap - EXIT

shasum -a 256 "Ice-$version.dmg" "Ice-$version.zip" > SHA256SUMS.txt
cat SHA256SUMS.txt
echo "::notice title=Packaged::Ice-$version.dmg and .zip (app version $shown_version)"
