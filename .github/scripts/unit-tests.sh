#!/usr/bin/env bash
#
# Builds and runs the standalone unit tests in Tests/. Each test is a small
# executable compiled together with the app sources it checks; none of them
# launches Ice, posts events or needs permissions.

set -uo pipefail

out="$(mktemp -d)"
failures=0

run() {
    local name="$1"; shift
    echo "::group::$name"
    if xcrun swiftc -parse-as-library -O "$@" -o "$out/$name" 2> "$out/$name.log"; then
        if "$out/$name"; then
            echo "::endgroup::"
            return
        fi
        echo "::endgroup::"
        echo "::error title=Unit tests::$name failed"
    else
        cat "$out/$name.log"
        echo "::endgroup::"
        grep -E 'error:' "$out/$name.log" | head -5 | while IFS= read -r line; do
            echo "::error title=$name does not compile::$line"
        done
    fi
    failures=$((failures + 1))
}

run AverageColorTests \
    Ice/Utilities/CGImage+AverageColor.swift Tests/AverageColorTests.swift
run MacOS27DynamicItemStateTests \
    Ice/MenuBar/MenuBarItems/MacOS27DynamicItemState.swift Tests/MacOS27DynamicItemStateTests.swift
run MacOS27LayoutOwnerTests \
    Ice/MenuBar/MenuBarItems/MacOS27DynamicItemState.swift Tests/MacOS27LayoutOwnerTests.swift
run MenuBarGlyphImageTests \
    Ice/MenuBar/LayoutBar/MenuBarGlyphImage.swift Tests/MenuBarGlyphImageTests.swift
run MenuBarOverlayGeometryTests \
    Ice/MenuBar/Appearance/MenuBarOverlayGeometry.swift Tests/MenuBarOverlayGeometryTests.swift
run NativeMenuBarBoundaryTests \
    Ice/MenuBar/MenuBarItems/MacOS27NativeBoundary.swift Tests/NativeMenuBarBoundaryTests.swift
run NativeDragVisibilityStateTests \
    Ice/MenuBar/MenuBarItems/MacOS27NativeBoundary.swift Tests/NativeDragVisibilityStateTests.swift

if xcrun clang -c Tests/SpaceTypeBridgeFixture.c -o "$out/fixture.o"; then
    run SpaceTypeBridgeTests \
        Shared/Bridging/Shims.swift Tests/SpaceTypeBridgeTests.swift "$out/fixture.o"
else
    echo "::error title=Unit tests::SpaceTypeBridgeFixture.c does not compile"
    failures=$((failures + 1))
fi

if [[ $failures -ne 0 ]]; then
    echo "::error title=Unit tests::$failures test executable(s) failed"
    exit 1
fi
echo "::notice title=Unit tests::All test executables passed"
