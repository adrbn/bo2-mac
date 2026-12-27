#!/bin/bash
# Builds tools/unc/test_directory.cpp with the UNC directory client and runs it against the local mock directory.
# Loopback only: nothing reaches the real UNC. A few seconds, one core.
set -eu
cd "$(dirname "$0")/../.."
OUT=${TMPDIR:-/tmp}/bo2_unc_test; mkdir -p "$OUT"
clang++ -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined -O1 \
  tools/unc/test_directory.cpp runtime/win32/unc_directory.cpp -o "$OUT/test_directory"
PORT=${PORT:-$(( 21000 + RANDOM % 4000 ))}
python3 -I tools/unc/mock_directory.py --port "$PORT" > "$OUT/mock.log" 2>&1 &
MOCK=$!
trap 'kill $MOCK 2>/dev/null' EXIT
sleep 0.5
"$OUT/test_directory" "$PORT"
