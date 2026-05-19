# ===================================================
# Face / Thewin — Windows Clean & Optimize Script
# Safe PowerShell utility to clean junk and optimize PC
# ===================================================

Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "    Face / Thewin — Windows Cleaner & Optimizer" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""

# Check for Administrator privileges
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[!] Please run this PowerShell script as Administrator for best results!" -ForegroundColor Yellow
    Write-Host ""
}

# 1. Clear Temp Files
Write-Host "[1/3] Clearing Temporary Files..." -ForegroundColor Green
$tempPaths = @(
    "$env:TEMP\*",
    "C:\Windows\Temp\*",
    "C:\Windows\Prefetch\*"
)

foreach ($path in $tempPaths) {
    try {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host " - Cleared: $path" -ForegroundColor Gray
    } catch {
        # Some files might be locked, which is normal.
    }
}

# 2. Flush DNS Cache
Write-Host ""
Write-Host "[2/3] Flushing DNS Cache..." -ForegroundColor Green
try {
    Clear-DnsClientCache
    Write-Host " - DNS Cache Flushed successfully" -ForegroundColor Gray
} catch {
    Write-Host " - Skipping DNS Cache Flush (Privileges needed)" -ForegroundColor Yellow
}

# 3. Clean Delivery Optimization Files
Write-Host ""
Write-Host "[3/3] Cleaning Windows Delivery Optimization..." -ForegroundColor Green
if (Test-Path "C:\Windows\SoftwareDistribution\DeliveryOptimization") {
    try {
        Remove-Item -Path "C:\Windows\SoftwareDistribution\DeliveryOptimization\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host " - Delivery Optimization cleared" -ForegroundColor Gray
    } catch {}
}

Write-Host ""
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "    System Optimized Successfully! ✨" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""
Read-Host -Prompt "Press Enter to exit..."
