#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")/.."
output="$(swift test 2>&1)"
status=$?
grep -E "✘|error:|Test run" <<<"$output" | grep -vE "^error: (fatalError|Build failed)$" | sed -E 's/\x1b\[[0-9;]*m//g' | cut -c1-300
exit $status
