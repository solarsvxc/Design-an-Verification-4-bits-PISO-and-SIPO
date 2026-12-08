#!/usr/bin/env bash
# ==============================================================================
# Phase 5B Runner: Multi-Corner OpenSTA Signoff (TT / SS / FF) & SDF Generation
# ==============================================================================
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd -P)
OUT_DIR="$SCRIPT_DIR/results"
mkdir -p "$OUT_DIR"

export REPO_ROOT
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
export PDK="${PDK:-sky130A}"
LIB_DIR="$PDK_ROOT/$PDK/libs.ref/sky130_fd_sc_hd/lib"

export GATE_NETLIST="${GATE_NETLIST:-$REPO_ROOT/asic/semi_custom/results/converter_top/converter_top.nl.v}"
export SPEF_FILE="${SPEF_FILE:-$REPO_ROOT/asic/semi_custom/results/converter_top/converter_top.spef}"
export SDC_FILE="${SDC_FILE:-$REPO_ROOT/asic/constraints/converter_top.sdc}"

RPT_FILE="$OUT_DIR/sta_converter_top.rpt"
SDF_FILE="$OUT_DIR/converter_top.sdf"
rm -f "$RPT_FILE" "$SDF_FILE"

run_corner() {
  local corner="$1"
  local lib_base="$2"
  local sdf_target="$3"
  local lib_file=""

  if [ -f "$lib_base" ]; then
    lib_file="$lib_base"
  elif [ -f "${lib_base}.gz" ]; then
    lib_file="${lib_base}.gz"
  else
    echo "ERROR: Liberty file not found for corner $corner ($lib_base[.gz])" >&2
    exit 1
  fi

  echo "=== [Phase 5B] Running OpenSTA Corner: $corner ==="
  STA_CORNER="$corner" \
  SKY130_LIB="$lib_file" \
  SDF_OUT="$sdf_target" \
    sta -exit "$SCRIPT_DIR/sta_signoff.tcl" 2>&1 | tee -a "$RPT_FILE"
}

# 1. Typical corner (25C, 1.80V) — also exports post-route SDF for GLS
run_corner "tt_025C_1v80" "$LIB_DIR/sky130_fd_sc_hd__tt_025C_1v80.lib" "$SDF_FILE"
# 2. Slow-Slow corner (100C, 1.60V) — worst-case Setup
run_corner "ss_100C_1v60" "$LIB_DIR/sky130_fd_sc_hd__ss_100C_1v60.lib" ""
# 3. Fast-Fast corner (-40C, 1.95V) — worst-case Hold
run_corner "ff_n40C_1v95" "$LIB_DIR/sky130_fd_sc_hd__ff_n40C_1v95.lib" ""

test -s "$SDF_FILE"
grep -q "STA_PASS corner=tt_025C_1v80" "$RPT_FILE"
grep -q "STA_PASS corner=ss_100C_1v60" "$RPT_FILE"
grep -q "STA_PASS corner=ff_n40C_1v95" "$RPT_FILE"

echo "=== [Phase 5B] Multi-Corner OpenSTA PASSED -> $RPT_FILE (SDF: $SDF_FILE) ==="
