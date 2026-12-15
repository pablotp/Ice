#!/usr/bin/env bash
#
# Builds Ice.app without an Apple Developer team.
#
# The app is signed ad hoc ("-") with the hardened runtime off: library
# validation would otherwise refuse to load the embedded Sparkle framework,
# which keeps its own Team ID, and Ice would crash at launch.
#
# Usage: build.sh <output-dir> [extra xcodebuild settings...]
# Produces <output-dir>/Ice.app and build.log in the current directory.

set -euo pipefail

out_dir="${1:?usage: build.sh <output-dir> [settings...]}"
shift

derived="${DERIVED_DATA_PATH:-build}"

annotate_errors() {
    # Turn compiler errors into workflow annotations, so a failed build can be
    # read from the checks page without downloading the log.
    grep -E ': (fatal )?error: ' build.log | sort -u | head -40 | while IFS= read -r line; do
        if [[ "$line" =~ ^(/[^:]+):([0-9]+):([0-9]+):\ (fatal\ )?error:\ (.*)$ ]]; then
            file="${BASH_REMATCH[1]#"${GITHUB_WORKSPACE:-}/"}"
            echo "::error file=$file,line=${BASH_REMATCH[2]},col=${BASH_REMATCH[3]}::${BASH_REMATCH[5]}"
        else
            echo "::error::$line"
        fi
    done || true
    {
        echo "### Build failed"
        echo '```'
        grep -E 'error|BUILD FAILED|ARCHIVE FAILED' build.log | sort -u | head -60
        echo '```'
        echo "Last lines of the log:"
        echo '```'
        tail -40 build.log
        echo '```'
    } >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
    # Also surface the tail, since errors from tools other than the compiler
    # (package resolution, signing) do not match the pattern above.
    tail -15 build.log | while IFS= read -r line; do
        [[ -n "$line" ]] && echo "::warning title=build.log tail::$line"
    done || true
}

set +e
xcodebuild \
    -project Ice.xcodeproj \
    -scheme Ice \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -derivedDataPath "$derived" \
    CODE_SIGN_IDENTITY=- \
    CODE_SIGN_STYLE=Manual \
    DEVELOPMENT_TEAM= \
    PROVISIONING_PROFILE_SPECIFIER= \
    ENABLE_HARDENED_RUNTIME=NO \
    "$@" \
    build > build.log 2>&1
status=$?
set -e

if [[ $status -ne 0 ]]; then
    annotate_errors
    exit $status
fi

warnings="$(grep -c ': warning: ' build.log || true)"
echo "::notice title=Build succeeded::$warnings compiler warnings"

mkdir -p "$out_dir"
rm -rf "$out_dir/Ice.app"
ditto "$derived/Build/Products/Release/Ice.app" "$out_dir/Ice.app"

codesign --verify --deep --strict --verbose=2 "$out_dir/Ice.app"
