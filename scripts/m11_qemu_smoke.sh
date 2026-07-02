#!/usr/bin/env bash
set -euo pipefail

ISO_PATH="${1:-build/mcsos.iso}"
LOG_PATH="${2:-build/m11_qemu_serial.log}"

mkdir -p "$(dirname "$LOG_PATH")"

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "[FAIL] qemu-system-x86_64 tidak ditemukan" >&2
    exit 1
fi

if [ ! -f "$ISO_PATH" ]; then
    echo "[FAIL] ISO tidak ditemukan: $ISO_PATH" >&2
    echo "Jalankan build ISO dulu." >&2
    exit 1
fi

qemu-system-x86_64 \
    -M q35 \
    -m 256M \
    -bios /usr/share/OVMF/OVMF_CODE.fd \
    -drive if=pflash,format=raw,file=build/OVMF_VARS.fd \
    -cdrom "$ISO_PATH" \
    -serial file:"$LOG_PATH" \
    -display none \
    -no-reboot \
    -no-shutdown || true

echo "[OK] serial log tersimpan di $LOG_PATH"
