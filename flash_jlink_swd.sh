#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
CONFIG="${CONFIG:-$SCRIPT_DIR/openocd/jlink_swd.cfg}"
DEFAULT_FW="$SCRIPT_DIR/build/Debug/Dog_lower.elf"

FIRMWARE="${1:-${FIRMWARE:-$DEFAULT_FW}}"
OPENOCD_BIN="${OPENOCD:-openocd}"

die() {
  printf 'flash_jlink_swd.sh: %s\n' "$*" >&2
  exit 1
}

[[ -f "$CONFIG" ]] || die "OpenOCD config not found: $CONFIG"
[[ -f "$FIRMWARE" ]] || die "Firmware not found: $FIRMWARE (build first, e.g. cmake --build build/Debug)"
command -v "$OPENOCD_BIN" >/dev/null 2>&1 || die "OpenOCD not found: $OPENOCD_BIN (set OPENOCD=/path/to/openocd)"

if [[ "$FIRMWARE" == *.bin || "$FIRMWARE" == *.BIN ]]; then
  FLASH_CMD="init; halt; flash write_image erase \"$FIRMWARE\" 0x08000000; verify_image \"$FIRMWARE\" 0x08000000; reset run; shutdown"
else
  FLASH_CMD="init; halt; flash write_image erase \"$FIRMWARE\"; verify_image \"$FIRMWARE\"; reset run; shutdown"
fi

printf 'OpenOCD config: %s\n' "$CONFIG"
printf 'Firmware       : %s\n' "$FIRMWARE"

"$OPENOCD_BIN" -f "$CONFIG" -c "$FLASH_CMD"
