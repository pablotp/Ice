#!/usr/bin/env bash
#
# Selects the Xcode used for the build.
#
# If XCODE_VERSION is set (e.g. "26.2" or "27"), the newest installed Xcode
# whose version starts with it is used. Otherwise the newest installed
# release (non-beta) Xcode is used, falling back to the newest Xcode at all.

set -euo pipefail

# Works with the Bash 3.2 that ships with macOS (no mapfile).
candidates=()
while IFS= read -r line; do
    candidates+=("$line")
done < <(ls -d /Applications/Xcode*.app 2>/dev/null | sort -V)
if [[ ${#candidates[@]} -eq 0 ]]; then
    echo "::error title=Xcode::No Xcode installation found in /Applications"
    exit 1
fi

echo "Installed Xcode versions:"
printf '  %s\n' "${candidates[@]}"

version_of() {
    /usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$1/Contents/Info.plist" 2>/dev/null || echo "0"
}

selected=""
if [[ -n "${XCODE_VERSION:-}" ]]; then
    for app in "${candidates[@]}"; do
        if [[ "$(version_of "$app")" == "$XCODE_VERSION"* ]]; then
            selected="$app"
        fi
    done
    if [[ -z "$selected" ]]; then
        echo "::error title=Xcode::No installed Xcode matches XCODE_VERSION=$XCODE_VERSION"
        exit 1
    fi
else
    best_version="0"
    for app in "${candidates[@]}"; do
        # Skip symlinks (e.g. Xcode.app -> Xcode_26.1.app) and betas/RCs.
        [[ -L "$app" ]] && continue
        [[ "$app" =~ [Bb]eta|_RC|Release_Candidate ]] && continue
        v="$(version_of "$app")"
        if [[ "$(printf '%s\n%s\n' "$best_version" "$v" | sort -V | tail -1)" == "$v" ]]; then
            best_version="$v"
            selected="$app"
        fi
    done
    if [[ -z "$selected" ]]; then
        selected="${candidates[${#candidates[@]}-1]}"
    fi
fi

sudo xcode-select -s "$selected/Contents/Developer"
xcodebuild -version
sdk="$(xcrun --sdk macosx --show-sdk-version)"
os="$(sw_vers -productVersion)"
echo "::notice title=Toolchain::$(xcodebuild -version | head -1), macOS SDK $sdk, runner macOS $os"
