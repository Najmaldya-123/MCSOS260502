#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="$ROOT/build/proof"

mkdir -p "$OUT"

clang -ffreestanding -c "$ROOT/smoke/freestanding.c" -o "$OUT/a.o"
sha256sum "$OUT/a.o" | cut -d ' ' -f1 > "$OUT/hash1.txt"

sleep 1

clang -ffreestanding -c "$ROOT/smoke/freestanding.c" -o "$OUT/b.o"
sha256sum "$OUT/b.o" | cut -d ' ' -f1 > "$OUT/hash2.txt"

if diff "$OUT/hash1.txt" "$OUT/hash2.txt" >/dev/null; then
    echo "reproducible build PASSED"
else
    echo "reproducible build FAILED"
    exit 1
fi
