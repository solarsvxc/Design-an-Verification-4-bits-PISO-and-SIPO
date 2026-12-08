#!/usr/bin/env python3
"""Verify LibreLane / OpenLane 2 signoff metrics for a Sky130 Semi-Custom run."""
import json
import os
import sys


def main() -> int:
    if len(sys.argv) < 3:
        print("usage: check_signoff.py <metrics.json> <design_name>", file=sys.stderr)
        return 2

    metrics_path = sys.argv[1]
    design_name = sys.argv[2]

    if not os.path.isfile(metrics_path):
        print(f"ERROR: metrics.json not found at {metrics_path}", file=sys.stderr)
        return 1

    with open(metrics_path, "r", encoding="utf-8") as f:
        m = json.load(f)

    magic_drc = int(m.get("magic__drc_error__count", -1))
    klayout_drc = int(m.get("klayout__drc_error__count", 0) or 0)
    lvs_err = int(m.get("design__lvs_error__count", m.get("netgen__lvs_error__count", -1)))
    ant_err = int(m.get("route__antenna_violation__count", m.get("antenna__violating__nets", 0)) or 0)

    setup_vals = [
        float(v) for k, v in m.items()
        if ("timing__setup__wns" in k) and v is not None
    ]
    hold_vals = [
        float(v) for k, v in m.items()
        if ("timing__hold__wns" in k) and v is not None
    ]

    setup_wns = min(setup_vals) if setup_vals else -999.0
    hold_wns = min(hold_vals) if hold_vals else -999.0

    inst_area = float(m.get("design__instance__area", 0.0) or 0.0)
    stdcell_area = float(m.get("design__instance__area__stdcell", inst_area) or inst_area)
    die_area = float(m.get("design__die__area", 0.0) or 0.0)
    core_area = float(m.get("design__core__area", 0.0) or 0.0)
    stdcell_cnt = int(m.get("design__instance__count__stdcell", m.get("design__instance__count", 0)) or 0)
    pwr_total = m.get("power__total", None)
    pwr_leak = m.get("power__leakage__total", None)

    summary_lines = [
        f"=== Semi-Custom Signoff Summary: {design_name} ===",
        f"Magic DRC errors     : {magic_drc}",
        f"KLayout DRC errors   : {klayout_drc}",
        f"Netgen LVS errors    : {lvs_err}",
        f"Antenna violations   : {ant_err}",
        f"Worst Setup WNS (ns) : {setup_wns:.4f}",
        f"Worst Hold  WNS (ns) : {hold_wns:.4f}",
        f"StdCell Count        : {stdcell_cnt}",
        f"StdCell Area (um^2)  : {stdcell_area:.2f} (total inst: {inst_area:.2f})",
        f"Core / Die Area(um^2): {core_area:.2f} / {die_area:.2f}",
        f"STA Power Total / Lk : {pwr_total} / {pwr_leak}",
    ]
    summary_text = "\n".join(summary_lines)
    print(summary_text)

    out_dir = os.path.dirname(os.path.abspath(metrics_path))
    with open(os.path.join(out_dir, "signoff_summary.txt"), "w", encoding="utf-8") as sf:
        sf.write(summary_text + "\n")

    failures = []
    if magic_drc != 0:
        failures.append(f"magic_drc={magic_drc}")
    if klayout_drc != 0:
        failures.append(f"klayout_drc={klayout_drc}")
    if lvs_err != 0:
        failures.append(f"lvs_err={lvs_err}")
    if ant_err != 0:
        failures.append(f"antenna={ant_err}")
    if setup_wns < 0.0:
        failures.append(f"setup_wns={setup_wns:.4f}<0")
    if hold_wns < 0.0:
        failures.append(f"hold_wns={hold_wns:.4f}<0")

    if failures:
        print(f"SIGNOFF FAIL ({design_name}): {', '.join(failures)}", file=sys.stderr)
        return 1

    print(
        f"DRC=0 LVS=0 ANTENNA=0 SETUP_WNS={setup_wns:.3f}>=0 HOLD_WNS={hold_wns:.3f}>=0 — SIGNOFF PASS"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
