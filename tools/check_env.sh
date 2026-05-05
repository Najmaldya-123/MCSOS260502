#!/usr/bin/env bash
set -euo pipefail

echo "== TOOL VERSIONS =="

clang --version | head -n 1
ld.lld --version | head -n 1
qemu-system-x86_64 --version | head -n 1
gdb --version | head -n 1
python3 --version
git --version

echo ""
echo "== SYSTEM INFO =="

uname -a
lsb_release -a || true

echo ""
echo "== DONE =="
