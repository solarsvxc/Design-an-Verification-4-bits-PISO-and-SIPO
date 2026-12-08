#!/usr/bin/env bash
# ==============================================================================
# Phase 5A Runner: Formal Logic Equivalence Check (RTL vs Sky130 Netlist)
# Uses Yosys miter construction + ABC IC3/PDR unbounded sequential equivalence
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

if [ -z "${SKY130_LIB:-}" ]; then
  if [ -f "$LIB_DIR/sky130_fd_sc_hd__tt_025C_1v80.lib" ]; then
    SKY130_LIB="$LIB_DIR/sky130_fd_sc_hd__tt_025C_1v80.lib"
  elif [ -f "$LIB_DIR/sky130_fd_sc_hd__tt_025C_1v80.lib.gz" ]; then
    SKY130_LIB="$LIB_DIR/sky130_fd_sc_hd__tt_025C_1v80.lib.gz"
  else
    echo "ERROR: sky130_fd_sc_hd__tt_025C_1v80.lib[.gz] not found in $LIB_DIR" >&2
    exit 1
  fi
fi

TMP_LIB=""
MITER_AIG=$(mktemp /tmp/converter_top_miter_XXXXXX.aig)
cleanup() {
  rm -f "$MITER_AIG"
  if [ -n "$TMP_LIB" ] && [ -f "$TMP_LIB" ]; then
    rm -f "$TMP_LIB"
  fi
}
trap cleanup EXIT

if [[ "$SKY130_LIB" == *.gz ]]; then
  TMP_LIB=$(mktemp /tmp/sky130_lec_XXXXXX.lib)
  gzip -dc "$SKY130_LIB" > "$TMP_LIB"
  export SKY130_LIB="$TMP_LIB"
else
  export SKY130_LIB
fi

export MITER_AIG
export GATE_NETLIST="${GATE_NETLIST:-$REPO_ROOT/asic/semi_custom/results/converter_top/converter_top.nl.v}"

RPT_FILE="$OUT_DIR/lec_converter_top.rpt"

echo "=== [Phase 5A] Running Yosys Miter + ABC IC3/PDR Formal LEC ===" | tee "$RPT_FILE"
echo "  Gold RTL     : $REPO_ROOT/rtl/{p2s_4bit,s2p_4bit,converter_top}.v" | tee -a "$RPT_FILE"
echo "  Gate Netlist : $GATE_NETLIST" | tee -a "$RPT_FILE"
echo "  Liberty      : $SKY130_LIB" | tee -a "$RPT_FILE"

yosys -c "$SCRIPT_DIR/lec_converter_top.tcl" 2>&1 | tee -a "$RPT_FILE"
yosys-abc -c "read_aiger $MITER_AIG; print_stats; pdr" 2>&1 | tee -a "$RPT_FILE"

if ! grep -q "Property proved\." "$RPT_FILE"; then
  echo "ERROR: Formal equivalence proof failed (missing 'Property proved.')" >&2
  exit 1
fi

echo "Equivalence successfully proven!" | tee -a "$RPT_FILE"
echo "=== LEC_PASS: RTL (gold) and post-PnR Sky130 Netlist (gate) are formally equivalent ===" | tee -a "$RPT_FILE"
echo "=== [Phase 5A] LEC PASSED -> $RPT_FILE ==="
