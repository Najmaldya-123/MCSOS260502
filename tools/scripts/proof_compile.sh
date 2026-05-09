#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

SRC="$ROOT/smoke/freestanding.c"
OUTDIR="$ROOT/build/proof"

mkdir -p "$OUTDIR"

OBJ="$OUTDIR/freestanding.o"

clang \
-target x86_64-unknown-none \
-ffreestanding \
-fno-stack-protector \
-mno-red-zone \
-nostdlib \
-c "$SRC" \
-o "$OBJ"

file "$OBJ" > "$OUTDIR/file.txt"

readelf -h "$OBJ" > "$OUTDIR/readelf-header.txt"

objdump -d "$OBJ" > "$OUTDIR/objdump.txt"

echo "proof compile PASSED"
echo "artifact: $OBJ"
