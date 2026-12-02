#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")/.."
if grep -rn "//" Sources Tests scripts --include="*.swift"; then
    echo "check-comments: FAIL, remove the comments above"
    exit 1
fi
echo "check-comments: OK"
