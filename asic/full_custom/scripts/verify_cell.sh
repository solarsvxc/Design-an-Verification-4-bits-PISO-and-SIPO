#!/usr/bin/env bash
# Reusable Full-Custom Sky130 verification gate:
#   1) Xschem schematic -> SPICE netlist (.sch.spice)
#   2) Magic Tcl layout generation -> DRC == 0 -> GDS + LVS SPICE + RC PEX SPICE
#   3) Netgen LVS (.lvs.spice vs .sch.spice) -> "Circuits match uniquely"
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: verify_cell.sh <cell_name> [gen_tcl_script]" >&2
  exit 2
fi

CELL="$1"
FC_DIR=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
GEN_TCL="${2:-$FC_DIR/magic/gen_${CELL}.tcl}"
PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
SCH_FILE="$FC_DIR/xschem/${CELL}.sch"
OUT_DIR="$FC_DIR/results"
GEN_SPICE_DIR="$FC_DIR/spice/gen"
LVS_DIR="$FC_DIR/lvs"

mkdir -p "$OUT_DIR" "$GEN_SPICE_DIR" "$LVS_DIR" "$FC_DIR/magic/work"

if [ ! -f "$SCH_FILE" ]; then
  echo "ERROR: Schematic not found: $SCH_FILE" >&2
  exit 1
fi
if [ ! -f "$GEN_TCL" ]; then
  echo "ERROR: Magic generator Tcl not found: $GEN_TCL" >&2
  exit 1
fi
GEN_TCL="$(CDPATH= cd -- "$(dirname "$GEN_TCL")" && pwd -P)/$(basename "$GEN_TCL")"

echo "=== [1/3] Exporting Xschem SPICE netlist for $CELL ==="
(
  cd "$FC_DIR/xschem"
  xschem -n -s -q -x \
    --rcfile "$PDK_ROOT/sky130A/libs.tech/xschem/xschemrc" \
    --tcl "set top_subckt 1; set lvs_netlist 1" \
    -o "$GEN_SPICE_DIR" \
    -N "${CELL}.sch.spice" \
    "${CELL}.sch"
)
test -s "$GEN_SPICE_DIR/${CELL}.sch.spice"

echo "=== [2/3] Generating Magic layout, checking DRC, and extracting GDS/LVS/PEX for $CELL ==="
(
  cd "$FC_DIR/magic"
  rm -f "${CELL}.mag"
  magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$GEN_TCL"
)

DRC_RPT="$OUT_DIR/${CELL}_drc.rpt"
grep -q "^DRC_ERRORS=0$" "$DRC_RPT"
cat "$DRC_RPT"

echo "=== [3/3] Running Netgen LVS for $CELL ==="
SETUP_TCL="$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl"
LVS_RPT="$LVS_DIR/${CELL}_lvs.rpt"
rm -f "$LVS_RPT"

netgen -batch lvs \
  "$GEN_SPICE_DIR/${CELL}.lvs.spice $CELL" \
  "$GEN_SPICE_DIR/${CELL}.sch.spice $CELL" \
  "$SETUP_TCL" \
  "$LVS_RPT"

grep -q "Circuits match uniquely" "$LVS_RPT"
echo "LVS_MATCH_OK: $CELL"
