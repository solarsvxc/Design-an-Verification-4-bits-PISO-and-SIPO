param(
    [switch]$Wave
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot  = (Resolve-Path (Join-Path $ScriptDir "..\..")).Path

Push-Location $RepoRoot
try {
    if (-not (Get-Command iverilog -ErrorAction SilentlyContinue) -or
        -not (Get-Command vvp -ErrorAction SilentlyContinue)) {
        Write-Error "Icarus Verilog (iverilog / vvp) is not on PATH. Install via: scoop install iverilog gtkwave (or see docs/README.md)."
        exit 1
    }

    New-Item -ItemType Directory -Force -Path "sim/icarus" | Out-Null

    Write-Host "[1/2] Compiling RTL & Core Testbench (IEEE 1364-2001 -Wall)..." -ForegroundColor Cyan
    & iverilog -g2001 -Wall `
        -o "sim/icarus/converter_core.vvp" `
        "rtl/p2s_4bit.v" `
        "rtl/s2p_4bit.v" `
        "rtl/converter_top.v" `
        "tb/verilog/tb_converter_core.v"
    if ($LASTEXITCODE -ne 0) {
        Write-Error "iverilog compilation failed with exit code $LASTEXITCODE."
        exit $LASTEXITCODE
    }

    Write-Host "[2/2] Running vvp simulation..." -ForegroundColor Cyan
    $SimOutput = & vvp "sim/icarus/converter_core.vvp" 2>&1
    $VvpExit   = $LASTEXITCODE
    $SimOutput | ForEach-Object { Write-Host $_ }

    if (($VvpExit -ne 0) -or -not ($SimOutput -match "RESULT:\s+PASS")) {
        Write-Error "Simulation failed (vvp exit=$VvpExit)."
        exit 1
    }

    if (-not (Test-Path "sim/icarus/converter_core.vcd")) {
        Write-Error "Expected waveform file sim/icarus/converter_core.vcd was not generated."
        exit 1
    }

    Write-Host "[OK] Waveform written to sim/icarus/converter_core.vcd" -ForegroundColor Green

    if ($Wave) {
        if (-not (Get-Command gtkwave -ErrorAction SilentlyContinue)) {
            Write-Warning "gtkwave is not on PATH; open sim/icarus/converter_core.vcd with sim/icarus/signals.gtkw after installing GTKWave."
        } else {
            Write-Host "Opening GTKWave..." -ForegroundColor Cyan
            & gtkwave "sim/icarus/converter_core.vcd" "sim/icarus/signals.gtkw"
        }
    }
} finally {
    Pop-Location
}
