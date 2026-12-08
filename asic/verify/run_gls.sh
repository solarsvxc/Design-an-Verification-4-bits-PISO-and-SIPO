#!/usr/bin/env bash
# ==============================================================================
# Phase 5C Runner: Gate-Level Simulation (GLS) on SkyWater 130nm Netlist
#   1) Functional GLS (-DFUNCTIONAL -DUNIT_DELAY=#1)
#   2) Timing SDF-Annotated GLS (-gspecify -Ttyp -DENABLE_SDF)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd -P)
OUT_DIR="$SCRIPT_DIR/results"
mkdir -p "$OUT_DIR"

PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
PDK="${PDK:-sky130A}"
STDCELL_V_DIR="$PDK_ROOT/$PDK/libs.ref/sky130_fd_sc_hd/verilog"
PRIMS_V="$STDCELL_V_DIR/primitives.v"
CELLS_V="$STDCELL_V_DIR/sky130_fd_sc_hd.v"

GATE_NETLIST="${GATE_NETLIST:-$REPO_ROOT/asic/semi_custom/results/converter_top/converter_top.nl.v}"
SDF_FILE="${SDF_FILE:-$OUT_DIR/converter_top.sdf}"
TB_GLS="$REPO_ROOT/tb/gls/tb_converter_gls.v"

for f in "$PRIMS_V" "$CELLS_V" "$GATE_NETLIST" "$TB_GLS"; do
  if [ ! -f "$f" ]; then
    echo "ERROR: Required file not found: $f" >&2
    exit 1
  fi
done

echo "=== [Phase 5C-1] Functional Gate-Level Simulation (-DFUNCTIONAL) ==="
iverilog -g2012 \
  -DFUNCTIONAL \
  -DUNIT_DELAY=#1 \
  -DVCD_FILE=\"$OUT_DIR/converter_gls_func.vcd\" \
  -o "$OUT_DIR/tb_gls_func.vvp" \
  "$PRIMS_V" "$CELLS_V" "$GATE_NETLIST" "$TB_GLS"

vvp "$OUT_DIR/tb_gls_func.vvp" | tee "$OUT_DIR/gls_func_converter_top.log"
grep -q "GLS_RESULT: PASS" "$OUT_DIR/gls_func_converter_top.log"

if [ -s "$SDF_FILE" ]; then
  echo "=== [Phase 5C-2] Timing SDF-Annotated Gate-Level Simulation (-gspecify) ==="
  iverilog -g2012 \
    -gspecify \
    -Ttyp \
    -DENABLE_SDF \
    -DSDF_FILE=\"$SDF_FILE\" \
    -DVCD_FILE=\"$OUT_DIR/converter_gls_sdf.vcd\" \
    -o "$OUT_DIR/tb_gls_sdf.vvp" \
    "$PRIMS_V" "$CELLS_V" "$GATE_NETLIST" "$TB_GLS"

  vvp "$OUT_DIR/tb_gls_sdf.vvp" | tee "$OUT_DIR/gls_sdf_converter_top.log"
  grep -q "GLS_RESULT: PASS" "$OUT_DIR/gls_sdf_converter_top.log"
else
  echo "ERROR: SDF file missing at $SDF_FILE — run asic/verify/run_sta.sh first!" >&2
  exit 1
fi

echo "=== [Phase 5C] Functional + SDF GLS PASSED ==="
