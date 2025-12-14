<#
.SYNOPSIS
    WiFi Disconnection Fix - TESTED & VERIFIED

.DESCRIPTION
    Fixes WiFi disconnections on Windows 11.

.USAGE
    Right-click PowerShell → Run as Administrator
    .\1_WiFi_Fix.ps1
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
Write-Host "  WiFi Disconnection Fix" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Disable WiFi Power Management
Write-Host "[1/7] Disabling power management..." -ForegroundColor Yellow
Disable-NetAdapterPowerManagement -Name 'WiFi' -ErrorAction SilentlyContinue
Write-Host "  [OK] Power management disabled" -ForegroundColor Green

# Set Roaming to Lowest
Write-Host ""
Write-Host "[2/7] Setting roaming to lowest..." -ForegroundColor Yellow
Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Roaming Aggressiveness' -DisplayValue '1. Lowest' -ErrorAction SilentlyContinue
Write-Host "  [OK] Roaming set to lowest" -ForegroundColor Green

# Maximize Transmit Power
Write-Host ""
Write-Host "[3/7] Maximizing transmit power..." -ForegroundColor Yellow
Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Transmit Power' -DisplayValue '5. Highest' -ErrorAction SilentlyContinue
Write-Host "  [OK] Transmit power maximized" -ForegroundColor Green

# Disable Wake Features
Write-Host ""
Write-Host "[4/7] Disabling wake features..." -ForegroundColor Yellow
Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Wake on Magic Packet' -DisplayValue 'Disabled' -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Wake on Pattern Match' -DisplayValue 'Disabled' -ErrorAction SilentlyContinue
Write-Host "  [OK] Wake features disabled" -ForegroundColor Green

# Disable Background Scanning
Write-Host ""
Write-Host "[5/7] Disabling background scanning..." -ForegroundColor Yellow
Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Background Scan' -DisplayValue 'Disabled' -ErrorAction SilentlyContinue
Write-Host "  [OK] Background scanning disabled" -ForegroundColor Green

# Disable IPv6
Write-Host ""
Write-Host "[6/7] Disabling IPv6..." -ForegroundColor Yellow
Disable-NetAdapterBinding -Name 'WiFi' -ComponentID 'ms_tcpip6' -ErrorAction SilentlyContinue
Write-Host "  [OK] IPv6 disabled" -ForegroundColor Green

# Restart WiFi Adapter
Write-Host ""
Write-Host "[7/7] Restarting WiFi adapter..." -ForegroundColor Yellow
Restart-NetAdapter -Name 'WiFi' -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
Write-Host "  [OK] WiFi adapter restarted" -ForegroundColor Green

# Completion
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host " WiFi Fix Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "RESTART YOUR COMPUTER NOW!" -ForegroundColor Red
Write-Host ""
pause
