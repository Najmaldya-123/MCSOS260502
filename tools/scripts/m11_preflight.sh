#!/usr/bin/env bash
set -euo pipefail

echo "[M11] Preflight check"

command -v git >/dev/null || { echo "FAIL: git not found"; exit 1; }
command -v make >/dev/null || { echo "FAIL: make not found"; exit 1; }
command -v clang >/dev/null || { echo "FAIL: clang not found"; exit 1; }
command -v nm >/dev/null || { echo "FAIL: nm not found"; exit 1; }
command -v readelf >/dev/null || { echo "FAIL: readelf not found"; exit 1; }
command -v objdump >/dev/null || { echo "FAIL: objdump not found"; exit 1; }
command -v sha256sum >/dev/null || { echo "FAIL: sha256sum not found"; exit 1; }

echo "OK: M11 preflight passed"
