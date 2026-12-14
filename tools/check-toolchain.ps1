# Check or optionally repair the generic native Windows toolchain.
# This entry point never runs the project's own build or uses a ROM.
param(
    [switch]$Repair,
    [switch]$SkipCompile,
    [string]$VcpkgRoot = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$log = Join-Path $root 'toolchain-check.log'
try {
    Import-Module (Join-Path $PSScriptRoot 'native-toolchain.psm1') -Force -ErrorAction Stop
    $mode = if ($Repair) { 'Install' } else { 'Check' }
    $result = Invoke-NativeToolchain -Mode $mode -VcpkgRoot $VcpkgRoot -LogPath $log -SmokeTest:(-not $SkipCompile)
    Write-Host ""
    Write-Host "Log: $log"
    if ($result.Ready) { exit 0 }
    exit 1
} catch {
    Write-Host ("Toolchain check stopped: " + $_.Exception.Message) -ForegroundColor Red
    try { Add-Content -LiteralPath $log -Value ($_ | Out-String) -Encoding UTF8 } catch {}
    Write-Host "Log: $log"
    exit 1
}
