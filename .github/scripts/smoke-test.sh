#!/usr/bin/env bash
#
# Launches the built app and checks that it is still running after a while,
# without crashing. Permissions are not granted on CI, so Ice stops at its
# permissions window; this catches crashes at launch (missing libraries,
# signing problems, early assertions).

set -uo pipefail

app="${1:?usage: smoke-test.sh <path-to-Ice.app>}"
binary="$app/Contents/MacOS/Ice"
reports="$HOME/Library/Logs/DiagnosticReports"
marker="$(mktemp)"

"$binary" > smoke.log 2>&1 &
pid=$!
sleep 25

if kill -0 "$pid" 2>/dev/null; then
    echo "::notice title=Smoke test::Ice launched and was still running after 25 s on macOS $(sw_vers -productVersion)"
    kill "$pid" 2>/dev/null
    # Never wait on an app that does not quit: force it after 10 s.
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        kill -0 "$pid" 2>/dev/null || exit 0
        sleep 1
    done
    kill -9 "$pid" 2>/dev/null
    exit 0
fi

wait "$pid"
status=$?
echo "::error title=Smoke test::Ice exited with status $status within 25 s of launch"
tail -20 smoke.log | while IFS= read -r line; do
    [[ -n "$line" ]] && echo "::error title=Ice output::$line"
done
find "$reports" -newer "$marker" -name 'Ice*' 2>/dev/null | head -1 | while IFS= read -r report; do
    head -60 "$report" | grep -E 'Exception|Termination|Crashed|Thread 0|Library|Reason|"type"|"signal"' | head -15 | while IFS= read -r line; do
        echo "::error title=Crash report::$line"
    done
done
exit 1
