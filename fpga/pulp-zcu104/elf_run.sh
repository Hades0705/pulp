

#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

OPENOCD_BIN="${OPENOCD_BIN:-openocd}"
GDB_BIN="${GDB_BIN:-riscv32-unknown-elf-gdb}"
OPENOCD_CFG="${OPENOCD_CFG:-$SCRIPT_DIR/openocd-zcu104-olimex-jtag.cfg}"

# Check input arguments
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <application.elf>"
    exit 1
fi

if [[ ! -f "$1" ]]; then
    echo "Error: ELF file not found: $1"
    exit 1
fi

ELF_FILE="$(realpath "$1")"

# Check required tools
for tool in "$OPENOCD_BIN" "$GDB_BIN" readelf; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: Required tool not found: $tool"
        exit 1
    fi
done

if [[ ! -f "$OPENOCD_CFG" ]]; then
    echo "Error: OpenOCD configuration not found."
    exit 1
fi

# Read the application entry point
ENTRY_POINT="$(LC_ALL=C readelf -h "$ELF_FILE" |
    awk '/Entry point address:/ {print $NF}')"

if [[ ! "$ENTRY_POINT" =~ ^0x[0-9a-fA-F]+$ ]]; then
    echo "Error: Invalid ELF entry point."
    exit 1
fi

WORK_DIR="$(mktemp -d)"
OPENOCD_PID=""

# Clean up when exiting
cleanup() {
    if [[ -n "$OPENOCD_PID" ]]; then
        kill "$OPENOCD_PID" 2>/dev/null || true
        wait "$OPENOCD_PID" 2>/dev/null || true
    fi
    rm -rf "$WORK_DIR"
}

trap cleanup EXIT

# Start OpenOCD
echo "[INFO] Starting OpenOCD..."

"$OPENOCD_BIN" -f "$OPENOCD_CFG" \
    > "$WORK_DIR/openocd.log" 2>&1 &

OPENOCD_PID=$!

# Wait for target initialization
READY=0

for ((i=0; i<120; i++)); do
    if ! kill -0 "$OPENOCD_PID" 2>/dev/null; then
        break
    fi

    if grep -q "Ready for Remote Connections" \
        "$WORK_DIR/openocd.log"; then
        READY=1
        break
    fi

    sleep 1
done

if [[ "$READY" -ne 1 ]]; then
    echo "Error: OpenOCD initialization failed."
    cat "$WORK_DIR/openocd.log"
    exit 1
fi

echo "[INFO] OpenOCD is ready."
echo "[INFO] ELF file: $ELF_FILE"
echo "[INFO] Entry point: $ENTRY_POINT"

# Generate GDB commands
cat > "$WORK_DIR/run.gdb" <<EOF
set pagination off
set confirm off
target extended-remote localhost:3333
monitor halt
load
set \$pc = $ENTRY_POINT
continue
EOF

# Load and execute the application
"$GDB_BIN" -q -nx "$ELF_FILE" \
    -x "$WORK_DIR/run.gdb"
