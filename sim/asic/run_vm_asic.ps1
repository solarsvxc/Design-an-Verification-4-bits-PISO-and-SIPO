param(
    [ValidateSet("all", "phase6", "lec", "sta", "gls", "status")]
    [string]$Stage = "all",
    [string]$VmHost = "",
    [string]$VmUser = "hrexz",
    [string]$VmWorkDir = "/home/hrexz/vlsi_work/vlsi-1-core",
    [string]$Image = "hpretl/iic-osic-tools:latest"
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

# Auto-detect running VMware guest IP via vmrun if -VmHost was not explicitly supplied
if ([string]::IsNullOrWhiteSpace($VmHost)) {
    $vmrunCandidates = @(
        "D:\VMw\vmrun.exe",
        "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe",
        "C:\Program Files\VMware\VMware Workstation\vmrun.exe"
    )
    $vmrunExe = $vmrunCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $detectedIp = $null
    if ($vmrunExe) {
        $runningVmx = (& $vmrunExe list 2>$null | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne "" } | Select-Object -First 1)
        if ($runningVmx) {
            $ipOut = (& $vmrunExe getGuestIPAddress $runningVmx 2>$null | Select-Object -First 1)
            if ($ipOut -match '^\d+\.\d+\.\d+\.\d+$') {
                $detectedIp = $ipOut.Trim()
            }
        }
    }
    if ($detectedIp) {
        $VmHost = "${VmUser}@${detectedIp}"
    } else {
        $VmHost = "${VmUser}@192.168.1.7"
    }
}

Write-Host "=== [VLSI-1 ASIC Phase 5 & 6 Runner] Stage=$Stage VM=$VmHost ==="

# 1. Verify SSH connectivity
& ssh -o ConnectTimeout=5 -o BatchMode=yes $VmHost "echo VM_ONLINE"
if ($LASTEXITCODE -ne 0) {
    throw "Cannot reach Linux VM ($VmHost). Please power on the VMware Linux VM first."
}

if ($Stage -eq "status") {
    & ssh -o BatchMode=yes $VmHost "ls -la '$VmWorkDir/asic/semi_custom/results/converter_top' '$VmWorkDir/asic/verify/results' 2>/dev/null || true"
    exit 0
}

# 2. Sync workspace cleanly to VM (preserving cached runs/ & results/)
Write-Host "Syncing repo to $VmHost`:$VmWorkDir ..."
& ssh -o BatchMode=yes $VmHost "mkdir -p '$VmWorkDir' && rm -rf '$VmWorkDir/rtl' '$VmWorkDir/tb/gls' '$VmWorkDir/asic/constraints' '$VmWorkDir/asic/verify' '$VmWorkDir/asic/semi_custom/scripts' '$VmWorkDir/asic/semi_custom/converter_top'"
if ($LASTEXITCODE -ne 0) { throw "Remote directory prep failed." }

$tarCmd = "tar -C `"$RepoRoot`" --exclude=./.git --exclude=./.superpowers --exclude=./.licenses --exclude=./sim/waves --exclude=./asic/semi_custom/converter_top/runs -cf - rtl tb/gls asic/constraints asic/semi_custom/converter_top asic/semi_custom/scripts asic/verify | ssh -o BatchMode=yes $VmHost `"tar -C '$VmWorkDir' -xf -`""
cmd /c $tarCmd
if ($LASTEXITCODE -ne 0) { throw "Workspace sync to VM failed." }

# Normalize LF on synced scripts inside VM
& ssh -o BatchMode=yes $VmHost "find '$VmWorkDir/asic' -type f \( -name '*.sh' -o -name '*.tcl' -o -name '*.sdc' -o -name '*.py' -o -name '*.json' \) -exec sed -i 's/\r$//' {} +"

# 3. Build inner container command
$InnerCmd = switch ($Stage) {
    "phase6" { "bash asic/semi_custom/scripts/run_librelane.sh converter_top" }
    "lec"    { "bash asic/verify/run_lec.sh" }
    "sta"    { "bash asic/verify/run_sta.sh" }
    "gls"    { "bash asic/verify/run_gls.sh" }
    "all"    { "bash asic/semi_custom/scripts/run_librelane.sh converter_top && bash asic/verify/run_lec.sh && bash asic/verify/run_sta.sh && bash asic/verify/run_gls.sh" }
}

Write-Host "Running inside $Image : $InnerCmd"
& ssh -o BatchMode=yes $VmHost "docker run --rm -u `$(id -u):`$(id -g) -e PDK=sky130A -e PDK_ROOT=/foss/pdks -v '$VmWorkDir':/foss/designs/vlsi-1 -w /foss/designs/vlsi-1 $Image --skip bash -lc 'set -euo pipefail && $InnerCmd'"
if ($LASTEXITCODE -ne 0) { throw "ASIC stage '$Stage' failed inside Docker container." }

# 4. Pull generated signoff & verification results back to Windows
New-Item -ItemType Directory -Force -Path (Join-Path $RepoRoot "asic\semi_custom\results\converter_top") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $RepoRoot "asic\verify\results") | Out-Null

Write-Host "Fetching signoff & verification artifacts back to Windows..."
cmd /c "ssh -o BatchMode=yes $VmHost `"tar -C '$VmWorkDir/asic/semi_custom/results/converter_top' -cf - . 2>/dev/null || true`" | tar -C `"$RepoRoot\asic\semi_custom\results\converter_top`" -xf -"
cmd /c "ssh -o BatchMode=yes $VmHost `"tar -C '$VmWorkDir/asic/verify/results' -cf - . 2>/dev/null || true`" | tar -C `"$RepoRoot\asic\verify\results`" -xf -"

Write-Host "=== [DONE] ASIC Stage '$Stage' Completed Successfully ==="
