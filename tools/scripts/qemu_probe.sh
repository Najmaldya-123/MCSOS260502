#!/usr/bin/env bash
set -euo pipefail

echo "[qemu version]"
qemu-system-x86_64 --version | head -n 1

echo
echo "[ovmf check]"

if find /usr/share -iname "*OVMF*.fd" | grep -q .; then
echo "OVMF firmware found"
find /usr/share -iname "*OVMF*.fd"
else
echo "OVMF firmware NOT found"
exit 1
fi

echo
echo "qemu probe PASSED"
