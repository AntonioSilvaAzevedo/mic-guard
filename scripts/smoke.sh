#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build >/dev/null
helper="$(mktemp -d)/audio-input"
swiftc -O scripts/audio-input.swift -o "$helper"
stderr_log="$(mktemp)"
.build/debug/mic-guard 2>"$stderr_log" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
sleep 1
original="$("$helper" get)"
other="$("$helper" other)"
"$helper" set "$other"
sleep 1
"$helper" set "$original"
sleep 1
if ! kill -0 "$pid" 2>/dev/null; then
    echo "smoke: FAIL, mic-guard exited after an input change"
    cat "$stderr_log"
    exit 1
fi
if grep -qiE "data race|fatal error" "$stderr_log"; then
    echo "smoke: FAIL, runtime error on stderr"
    cat "$stderr_log"
    exit 1
fi
echo "smoke: OK"
