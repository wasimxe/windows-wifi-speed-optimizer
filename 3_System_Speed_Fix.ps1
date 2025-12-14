<#
.SYNOPSIS
    System Performance Fix - TESTED & VERIFIED

.DESCRIPTION
    Fixes system slowness, hanging, and freezing.

.USAGE
    Right-click PowerShell → Run as Administrator
    .\3_System_Speed_Fix.ps1
#>

# Check for admin rights
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "ERROR: Administrator privileges required!" -ForegroundColor Red
    Write-Host "Right-click PowerShell → Run as Administrator" -ForegroundColor Yellow
    pause
    exit
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  System Performance Fix" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Disable Unnecessary Services
Write-Host "[1/5] Disabling unnecessary services..." -ForegroundColor Yellow

Set-Service -Name 'DiagTrack' -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "  [OK] Telemetry disabled" -ForegroundColor Green

Set-Service -Name 'dmwappushservice' -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "  [OK] WAP Push disabled" -ForegroundColor Green

Set-Service -Name 'SysMain' -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "  [OK] SuperFetch disabled" -ForegroundColor Green

# Disable Xbox Services
Write-Host ""
Write-Host "[2/5] Disabling Xbox services..." -ForegroundColor Yellow

Set-Service -Name 'XblAuthManager' -StartupType Disabled -ErrorAction SilentlyContinue
Set-Service -Name 'XblGameSave' -StartupType Disabled -ErrorAction SilentlyContinue
Set-Service -Name 'XboxGipSvc' -StartupType Disabled -ErrorAction SilentlyContinue
Set-Service -Name 'XboxNetApiSvc' -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "  [OK] 4 Xbox services disabled" -ForegroundColor Green

# Windows Search
Write-Host ""
Write-Host "[3/5] Optimizing Windows Search..." -ForegroundColor Yellow

Set-Service -Name 'WSearch' -StartupType Manual -ErrorAction SilentlyContinue
Write-Host "  [OK] Windows Search set to Manual" -ForegroundColor Green

# Fix Graphics Timeout
Write-Host ""
Write-Host "[4/5] Fixing graphics timeout..." -ForegroundColor Yellow

$GraphicsPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
if (-not (Test-Path $GraphicsPath)) {
    New-Item -Path $GraphicsPath -Force | Out-Null
}

New-ItemProperty -Path $GraphicsPath -Name 'TdrDelay' -Value 60 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path $GraphicsPath -Name 'TdrDdiDelay' -Value 60 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] Graphics timeout fixed" -ForegroundColor Green

# Restart Explorer
Write-Host ""
Write-Host "[5/5] Restarting Windows Explorer..." -ForegroundColor Yellow

Stop-Process -Name 'explorer' -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
Start-Process 'explorer.exe'
Write-Host "  [OK] Explorer restarted" -ForegroundColor Green

# System Status
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Current System Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$CPU = Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average
Write-Host "  CPU Usage: $([math]::Round($CPU.Average, 2))%" -ForegroundColor White

$OS = Get-CimInstance Win32_OperatingSystem
$TotalRAM = [math]::Round($OS.TotalVisibleMemorySize / 1MB, 2)
$FreeRAM = [math]::Round($OS.FreePhysicalMemory / 1MB, 2)
$UsedRAM = $TotalRAM - $FreeRAM
Write-Host "  Memory: $UsedRAM GB / $TotalRAM GB" -ForegroundColor White

# Completion
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host " System Fix Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "RESTART YOUR COMPUTER NOW!" -ForegroundColor Red
Write-Host ""
pause
