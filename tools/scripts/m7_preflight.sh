#!/usr/bin/env bash
set -euo pipefail

echo "[M7-PREFLIGHT] checking..."

command -v clang >/dev/null
command -v ld.lld >/dev/null
command -v objdump >/dev/null
command -v nm >/dev/null
command -v readelf >/dev/null

test -f kernel/core/vmm.c
test -f tests/test_vmm_host.c
test -f tools/scripts/grade_m7.sh

echo "[PASS] M7 preflight selesai"
