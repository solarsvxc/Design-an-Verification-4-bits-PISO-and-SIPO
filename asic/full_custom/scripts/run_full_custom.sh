#!/usr/bin/env bash
# End-to-end Full-Custom Sky130 signoff runner:
#   1) Hierarchical Xschem -> Magic DRC=0 -> GDS/LVS/PEX -> Netgen LVS=Match (all 10 cells)
#   2) Post-layout RC PEX ngspice verification (cmos_nor2, bitslice_1bit, converter_top)
#   3) Headless KLayout GDSII -> PNG rendering into docs/report/images/
set -euo pipefail

FC_DIR=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)

CELLS=(
  cmos_inv
  cmos_nand2
  cmos_nor2
  cmos_tri_inv
  cmos_mux2
  cmos_dffr
  bitslice_1bit
  p2s_4bit
  s2p_4bit
  converter_top
)

for cell in "${CELLS[@]}"; do
  echo "================================================================="
  echo "  FULL-CUSTOM VERIFY: $cell"
  echo "================================================================="
  bash "$FC_DIR/scripts/verify_cell.sh" "$cell"
done

echo "================================================================="
echo "  POST-LAYOUT RC PEX NGSPICE VERIFICATION"
echo "================================================================="
(
  cd "$FC_DIR/spice"
  ngspice -b tb_cmos_nor2.spice > "$FC_DIR/results/cmos_nor2_sim.log" 2>&1
  grep -q "CMOS_NOR2_POST: PASS" "$FC_DIR/results/cmos_nor2_sim.log"
  echo "CMOS_NOR2_POST: PASS"

  ngspice -b tb_bitslice_1bit.spice > "$FC_DIR/results/bitslice_1bit_sim.log" 2>&1
  grep -q "BITSLICE_POST: PASS" "$FC_DIR/results/bitslice_1bit_sim.log"
  echo "BITSLICE_POST: PASS"

  ngspice -b tb_fc_converter_top_post.spice > "$FC_DIR/results/converter_top_post_sim.log" 2>&1
  grep -q "FC_CONVERTER_TOP_POST: PASS" "$FC_DIR/results/converter_top_post_sim.log"
  echo "FC_CONVERTER_TOP_POST: PASS"
)

echo "================================================================="
echo "  RENDERING GDSII LAYOUT PNG IMAGES"
echo "================================================================="
bash "$FC_DIR/scripts/render_gds.sh"

echo "=== FULL_CUSTOM_SIGNOFF: ALL PASS ==="
