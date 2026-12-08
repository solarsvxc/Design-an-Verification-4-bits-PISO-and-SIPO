#!/usr/bin/env bash
# ==============================================================================
# Phase 6: Semi-Custom Physical Design (RTL-to-GDSII) via LibreLane / OpenROAD
# Target: converter_top (p2s_4bit + s2p_4bit) on SkyWater 130nm (sky130A)
# Stages: Synthesis -> Floorplan -> Placement -> CTS -> Routing -> SPEF -> DRC/LVS
# ==============================================================================
set -euo pipefail

DESIGN="${1:-converter_top}"
SEMI_DIR=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
DESIGN_DIR="$SEMI_DIR/$DESIGN"
OUT_DIR="$SEMI_DIR/results/$DESIGN"

if command -v librelane >/dev/null 2>&1; then
  FLOW_BIN="librelane"
elif command -v openlane >/dev/null 2>&1; then
  FLOW_BIN="openlane"
else
  echo "ERROR: neither librelane nor openlane found in PATH" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
cd "$DESIGN_DIR"

echo "=== [Phase 6] Running $FLOW_BIN RTL-to-GDSII for $DESIGN ==="
"$FLOW_BIN" \
  --manual-pdk \
  --pdk-root "${PDK_ROOT:-/foss/pdks}" \
  -p "${PDK:-sky130A}" \
  --run-tag signoff \
  --overwrite \
  config.json

RUN_DIR="$DESIGN_DIR/runs/signoff"
FINAL_DIR="$RUN_DIR/final"

cp -f "$FINAL_DIR/gds/$DESIGN.gds" "$OUT_DIR/$DESIGN.gds"
cp -f "$FINAL_DIR/def/$DESIGN.def" "$OUT_DIR/$DESIGN.def"
cp -f "$FINAL_DIR/pnl/$DESIGN.pnl.v" "$OUT_DIR/$DESIGN.pnl.v"
cp -f "$FINAL_DIR/nl/$DESIGN.nl.v" "$OUT_DIR/$DESIGN.nl.v"
cp -f "$FINAL_DIR/metrics.json" "$OUT_DIR/metrics.json"

SPEF_NOM=$(find "$FINAL_DIR/spef" -path "*nom*" -name "*.spef" 2>/dev/null | head -n 1 || true)
if [ -z "$SPEF_NOM" ]; then
  SPEF_NOM=$(find "$FINAL_DIR/spef" -name "*.spef" 2>/dev/null | sort | head -n 1 || true)
fi
if [ -n "$SPEF_NOM" ]; then
  cp -f "$SPEF_NOM" "$OUT_DIR/$DESIGN.spef"
fi

if [ -f "$FINAL_DIR/spice/$DESIGN.spice" ]; then
  cp -f "$FINAL_DIR/spice/$DESIGN.spice" "$OUT_DIR/$DESIGN.lvs.spice"
else
  LVS_SPICE=$(find "$RUN_DIR" -name "$DESIGN.lef.spice" -o -name "$DESIGN.spice" 2>/dev/null | sort | head -n 1 || true)
  if [ -n "$LVS_SPICE" ]; then
    cp -f "$LVS_SPICE" "$OUT_DIR/$DESIGN.lvs.spice"
  fi
fi

# Fail-closed standalone Netgen LVS verification against powered post-PnR Verilog netlist
SETUP_TCL="${PDK_ROOT:-/foss/pdks}/${PDK:-sky130A}/libs.tech/netgen/sky130A_setup.tcl"
rm -f "$OUT_DIR/netgen_lvs.rpt"
netgen -batch lvs \
  "$OUT_DIR/$DESIGN.lvs.spice $DESIGN" \
  "$OUT_DIR/$DESIGN.pnl.v $DESIGN" \
  "$SETUP_TCL" \
  "$OUT_DIR/netgen_lvs.rpt" \
  -blackbox

grep -q "Circuits match uniquely" "$OUT_DIR/netgen_lvs.rpt"

# Verify signoff thresholds (DRC=0, LVS=0, Antenna=0, Setup/Hold WNS>=0)
python3 "$SEMI_DIR/scripts/check_signoff.py" "$OUT_DIR/metrics.json" "$DESIGN"

echo "=== [Phase 6] Saved Semi-Custom GDSII & Signoff artifacts to $OUT_DIR ==="
ls -lh "$OUT_DIR"
