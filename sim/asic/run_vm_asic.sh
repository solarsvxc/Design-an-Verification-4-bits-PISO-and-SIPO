#!/usr/bin/env bash
# ==============================================================================
# Host-to-VM Runner for ASIC Phase 6 (RTL-to-GDSII) & Phase 5 (LEC + STA + GLS)
# Usage: bash sim/asic/run_vm_asic.sh [all|phase6|lec|sta|gls|status]
# ==============================================================================
set -euo pipefail

STAGE="${1:-all}"
VM_SSH_HOST="${VM_SSH_HOST:-hrexz@192.168.1.7}"
VM_WORK_DIR="${VM_WORK_DIR:-/home/hrexz/vlsi_work/vlsi-1-core}"
IIC_IMAGE="${IIC_IMAGE:-hpretl/iic-osic-tools:latest}"

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd -P)

echo "=== [VLSI-1 ASIC Phase 5 & 6 Runner] Stage=$STAGE VM=$VM_SSH_HOST ==="
ssh -n -o ConnectTimeout=5 -o BatchMode=yes "$VM_SSH_HOST" "echo VM_ONLINE"

if [ "$STAGE" = "status" ]; then
  ssh -n -o BatchMode=yes "$VM_SSH_HOST" \
    "ls -la '$VM_WORK_DIR/asic/semi_custom/results/converter_top' '$VM_WORK_DIR/asic/verify/results' 2>/dev/null || true"
  exit 0
fi

ssh -n -o BatchMode=yes "$VM_SSH_HOST" "
  set -euo pipefail
  mkdir -p '$VM_WORK_DIR'
  rm -rf '$VM_WORK_DIR/rtl' '$VM_WORK_DIR/tb/gls' '$VM_WORK_DIR/asic/constraints' \
         '$VM_WORK_DIR/asic/verify' '$VM_WORK_DIR/asic/semi_custom/scripts' \
         '$VM_WORK_DIR/asic/semi_custom/converter_top'
"

tar -C "$REPO_ROOT" \
  --exclude='./asic/semi_custom/converter_top/runs' \
  -cf - rtl tb/gls asic/constraints asic/semi_custom/converter_top asic/semi_custom/scripts asic/verify \
  | ssh -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR' -xf -"

ssh -n -o BatchMode=yes "$VM_SSH_HOST" \
  "find '$VM_WORK_DIR/asic' -type f \( -name '*.sh' -o -name '*.tcl' -o -name '*.sdc' -o -name '*.py' -o -name '*.json' \) -exec sed -i 's/\r\$//' {} +"

case "$STAGE" in
  phase6) INNER_CMD="bash asic/semi_custom/scripts/run_librelane.sh converter_top" ;;
  lec)    INNER_CMD="bash asic/verify/run_lec.sh" ;;
  sta)    INNER_CMD="bash asic/verify/run_sta.sh" ;;
  gls)    INNER_CMD="bash asic/verify/run_gls.sh" ;;
  all)    INNER_CMD="bash asic/semi_custom/scripts/run_librelane.sh converter_top && bash asic/verify/run_lec.sh && bash asic/verify/run_sta.sh && bash asic/verify/run_gls.sh" ;;
  *)      echo "ERROR: Unknown stage '$STAGE' (expected all|phase6|lec|sta|gls|status)" >&2; exit 2 ;;
esac

ssh -n -o BatchMode=yes "$VM_SSH_HOST" "docker run --rm -u \$(id -u):\$(id -g) -e PDK=sky130A -e PDK_ROOT=/foss/pdks -v '$VM_WORK_DIR':/foss/designs/vlsi-1 -w /foss/designs/vlsi-1 '$IIC_IMAGE' --skip bash -lc 'set -euo pipefail && $INNER_CMD'"

mkdir -p "$REPO_ROOT/asic/semi_custom/results/converter_top" "$REPO_ROOT/asic/verify/results"
ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/semi_custom/results/converter_top' -cf - . 2>/dev/null || true" \
  | tar -C "$REPO_ROOT/asic/semi_custom/results/converter_top" -xf - || true
ssh -n -o BatchMode=yes "$VM_SSH_HOST" "tar -C '$VM_WORK_DIR/asic/verify/results' -cf - . 2>/dev/null || true" \
  | tar -C "$REPO_ROOT/asic/verify/results" -xf - || true

echo "=== [DONE] ASIC Stage '$STAGE' Completed Successfully ==="
