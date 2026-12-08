#!/usr/bin/env bash
# ==============================================================================
# Host-to-VM Runner for ASIC Semi-Custom (Phase 6/5) & Full-Custom Sky130 Flow
# Usage: bash sim/asic/run_vm_asic.sh [all|phase6|lec|sta|gls|full_custom|status]
# ==============================================================================
set -euo pipefail

STAGE="${1:-all}"
VM_SSH_HOST="${VM_SSH_HOST:-hrexz@192.168.1.7}"
VM_WORK_DIR="${VM_WORK_DIR:-/home/hrexz/vlsi_work/vlsi-1-core}"
IIC_IMAGE="${IIC_IMAGE:-hpretl/iic-osic-tools:latest}"

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd -P)

echo "=== [VLSI-1 ASIC Full-Custom & Semi-Custom Runner] Stage=$STAGE VM=$VM_SSH_HOST ==="
ssh -n -o ConnectTimeout=5 -o BatchMode=yes "$VM_SSH_HOST" "echo VM_ONLINE"

if [ "$STAGE" = "status" ]; then
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" \
    "ls -la '$VM_WORK_DIR/asic/semi_custom/results/converter_top' '$VM_WORK_DIR/asic/verify/results' '$VM_WORK_DIR/asic/full_custom/results' 2>/dev/null || true"
  exit 0
fi

ssh -n -o BatchMode=yes "$VM_SSH_HOST" "
  set -euo pipefail
  mkdir -p '$VM_WORK_DIR'
  rm -rf '$VM_WORK_DIR/rtl' '$VM_WORK_DIR/tb/gls' '$VM_WORK_DIR/asic/constraints' \
         '$VM_WORK_DIR/asic/verify' '$VM_WORK_DIR/asic/semi_custom/scripts' \
         '$VM_WORK_DIR/asic/semi_custom/converter_top' \
         '$VM_WORK_DIR/asic/full_custom/xschem' '$VM_WORK_DIR/asic/full_custom/magic' \
         '$VM_WORK_DIR/asic/full_custom/scripts' '$VM_WORK_DIR/asic/full_custom/spice'
"

tar -C "$REPO_ROOT" \
  --exclude='./asic/semi_custom/converter_top/runs' \
  --exclude='./asic/full_custom/spice/gen' \
  -cf - rtl tb/gls asic/constraints asic/semi_custom/converter_top asic/semi_custom/scripts asic/verify \
        asic/full_custom/xschem asic/full_custom/magic asic/full_custom/scripts asic/full_custom/spice \
  | ssh -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR' -xf -"

ssh -n -o BatchMode=yes "$VM_SSH_HOST" \
  "find '$VM_WORK_DIR/asic' -type f \( -name '*.sh' -o -name '*.tcl' -o -name '*.sdc' -o -name '*.py' -o -name '*.json' -o -name '*.spice' \) -exec sed -i 's/\r\$//' {} +"

case "$STAGE" in
  phase6)      INNER_CMD="bash asic/semi_custom/scripts/run_librelane.sh converter_top" ;;
  lec)         INNER_CMD="bash asic/verify/run_lec.sh" ;;
  sta)         INNER_CMD="bash asic/verify/run_sta.sh" ;;
  gls)         INNER_CMD="bash asic/verify/run_gls.sh" ;;
  full_custom) INNER_CMD="bash asic/full_custom/scripts/run_full_custom.sh" ;;
  all)         INNER_CMD="bash asic/semi_custom/scripts/run_librelane.sh converter_top && bash asic/verify/run_lec.sh && bash asic/verify/run_sta.sh && bash asic/verify/run_gls.sh && bash asic/full_custom/scripts/run_full_custom.sh" ;;
  *)           echo "ERROR: Unknown stage '$STAGE' (expected all|phase6|lec|sta|gls|full_custom|status)" >&2; exit 2 ;;
esac

ssh -n -o BatchMode=yes "$VM_SSH_HOST" "docker run --rm -u \$(id -u):\$(id -g) -e PDK=sky130A -e PDK_ROOT=/foss/pdks -v '$VM_WORK_DIR':/foss/designs/vlsi-1 -w /foss/designs/vlsi-1 '$IIC_IMAGE' --skip bash -lc 'set -euo pipefail && $INNER_CMD'"

mkdir -p "$REPO_ROOT/asic/semi_custom/results/converter_top" "$REPO_ROOT/asic/verify/results" \
         "$REPO_ROOT/asic/full_custom/results" "$REPO_ROOT/asic/full_custom/lvs" \
         "$REPO_ROOT/asic/full_custom/spice/gen" "$REPO_ROOT/docs/report/images"

if [ "$STAGE" != "full_custom" ]; then
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/semi_custom/results/converter_top' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/semi_custom/results/converter_top" -xf - || true
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/verify/results' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/verify/results" -xf - || true
fi

if [ "$STAGE" = "full_custom" ] || [ "$STAGE" = "all" ]; then
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/full_custom/results' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/full_custom/results" -xf - || true
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/full_custom/lvs' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/full_custom/lvs" -xf - || true
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/full_custom/magic' -cf - *.mag 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/full_custom/magic" -xf - || true
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/full_custom/spice/gen' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/asic/full_custom/spice/gen" -xf - || true
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/docs/report/images' -cf - . 2>/dev/null || true" \
    | tar -C "$REPO_ROOT/docs/report/images" -xf - || true
fi

echo "=== [DONE] ASIC Stage '$STAGE' Completed Successfully ==="
