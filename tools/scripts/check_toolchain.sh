#!/usr/bin/env bash
set -euo pipefail

REQUIRED_TOOLS=(
git
make
cmake
ninja
clang
ld.lld
llvm-objdump
readelf
objdump
nm
nasm
qemu-system-x86_64
gdb
python3
shellcheck
cppcheck
clang-tidy
)

FAILED=0

echo "[checking toolchain]"

for tool in "${REQUIRED_TOOLS[@]}"; do
if command -v "$tool" >/dev/null 2>&1; then
echo "[OK] $tool"
else
echo "[MISSING] $tool"
FAILED=1
fi
done

echo

if [[ "$FAILED" -ne 0 ]]; then
echo "toolchain check FAILED"
exit 1
fi

echo "toolchain check PASSED"
