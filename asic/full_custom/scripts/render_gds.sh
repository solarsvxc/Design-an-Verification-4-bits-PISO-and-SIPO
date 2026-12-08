#!/usr/bin/env bash
# Headless GDSII -> PNG layout renderer using KLayout + SkyWater 130nm layer properties
set -euo pipefail

FC_DIR=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$FC_DIR/../.." && pwd -P)
PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
LYP_FILE="${LYP_FILE:-$PDK_ROOT/sky130A/libs.tech/klayout/tech/sky130A.lyp}"
OUT_DIR="$REPO_ROOT/docs/report/images"
mkdir -p "$OUT_DIR"

export QT_QPA_PLATFORM=offscreen

python3 - "$REPO_ROOT" "$LYP_FILE" "$OUT_DIR" << 'PYEOF'
import os
import sys
import klayout.lay as lay
import klayout.db as db

repo_root, lyp_file, out_dir = sys.argv[1], sys.argv[2], sys.argv[3]

targets = [
    (os.path.join(repo_root, "asic/full_custom/results/converter_top.gds"),
     os.path.join(out_dir, "converter_top_fc.png"), 2400, True),
    (os.path.join(repo_root, "asic/full_custom/results/bitslice_1bit.gds"),
     os.path.join(out_dir, "bitslice_1bit_fc.png"), 2400, True),
    (os.path.join(repo_root, "asic/semi_custom/results/converter_top/converter_top.gds"),
     os.path.join(out_dir, "converter_top_semi.png"), 1800, True),
]

for gds_path, png_path, width, show_text in targets:
    if not os.path.isfile(gds_path):
        print(f"[SKIP] GDS not found: {gds_path}")
        continue

    layout = db.Layout()
    layout.read(gds_path)
    bbox = layout.top_cell().dbbox()
    pad_x = max(bbox.width() * 0.04, 0.5)
    pad_y = max(bbox.height() * 0.06, 0.5)
    target_box = db.DBox(bbox.left - pad_x, bbox.bottom - pad_y, bbox.right + pad_x, bbox.top + pad_y)
    height = max(360, int(round(width * (target_box.height() / target_box.width()))))

    lv = lay.LayoutView()
    lv.set_config("background-color", "#0f1419")
    lv.set_config("grid-visible", "false")
    lv.set_config("text-visible", "true" if show_text else "false")
    lv.set_config("text-font", "0")
    lv.load_layout(gds_path, 0)
    if os.path.isfile(lyp_file):
        lv.load_layer_props(lyp_file)
    lv.max_hier()
    lv.save_image_with_options(png_path, width, height, 0, 0, 0, target_box, False)
    sz = os.path.getsize(png_path)
    print(f"[RENDER_OK] {os.path.relpath(png_path, repo_root)} ({width}x{height}, {sz} bytes)")
PYEOF
