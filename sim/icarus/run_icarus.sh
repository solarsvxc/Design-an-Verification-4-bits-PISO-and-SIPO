#!/usr/bin/env bash
set -euo pipefail

OPEN_WAVE=0
for arg in "$@"; do
    case "$arg" in
        --wave|-Wave|-w)
            OPEN_WAVE=1
            ;;
        *)
            echo "Usage: $0 [--wave]" >&2
            exit 2
            ;;
    esac
done

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd -P)"
cd "$REPO_ROOT"

if ! command -v iverilog >/dev/null 2>&1 || ! command -v vvp >/dev/null 2>&1; then
    echo "[ERROR] iverilog / vvp not found on PATH. Install Icarus Verilog first (see docs/README.md)." >&2
    exit 1
fi

mkdir -p sim/icarus

echo "[1/2] Compiling RTL & Core Testbench (iverilog -g2001 -Wall)..."
iverilog -g2001 -Wall \
    -o sim/icarus/converter_core.vvp \
    rtl/p2s_4bit.v \
    rtl/s2p_4bit.v \
    rtl/converter_top.v \
    tb/verilog/tb_converter_core.v

echo "[2/2] Running vvp simulation..."
SIM_LOG="$(mktemp)"
trap 'rm -f "$SIM_LOG"' EXIT
vvp sim/icarus/converter_core.vvp | tee "$SIM_LOG"

if ! grep -q "RESULT: PASS" "$SIM_LOG"; then
    echo "[ERROR] Simulation did not report RESULT: PASS." >&2
    exit 1
fi

if [ ! -s sim/icarus/converter_core.vcd ]; then
    echo "[ERROR] Expected non-empty sim/icarus/converter_core.vcd was not generated." >&2
    exit 1
fi

echo "[OK] Waveform written to sim/icarus/converter_core.vcd"

if [ "$OPEN_WAVE" -eq 1 ]; then
    if command -v gtkwave >/dev/null 2>&1; then
        gtkwave sim/icarus/converter_core.vcd sim/icarus/signals.gtkw &
    else
        echo "[WARN] gtkwave not found on PATH; open sim/icarus/converter_core.vcd with sim/icarus/signals.gtkw." >&2
    fi
fi
