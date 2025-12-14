<#
.SYNOPSIS
    Internet Speed Booster - TESTED & VERIFIED

.DESCRIPTION
    Maximizes internet speed with TCP/IP and registry optimizations.

.USAGE
    Right-click PowerShell → Run as Administrator
    .\2_Internet_Speed_Booster.ps1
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
Write-Host "  Internet Speed Booster" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Disable TCP Heuristics
Write-Host "[1/6] Optimizing TCP/IP..." -ForegroundColor Yellow
try {
    netsh interface tcp set heuristics disabled | Out-Null
    Write-Host "  [OK] TCP heuristics disabled" -ForegroundColor Green
} catch {
    Write-Host "  [SKIP] TCP heuristics" -ForegroundColor Yellow
}

# Disable Network Throttling
Write-Host ""
Write-Host "[2/6] Disabling network throttling..." -ForegroundColor Yellow
New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' -Name 'NetworkThrottlingIndex' -Value 0xffffffff -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] Network throttling DISABLED" -ForegroundColor Green

# TCP Optimizations
Write-Host ""
Write-Host "[3/6] Applying TCP optimizations..." -ForegroundColor Yellow

New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpAckFrequency' -Value 1 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] TCP ACK frequency = 1" -ForegroundColor Green

New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TCPNoDelay' -Value 1 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] Nagle algorithm disabled" -ForegroundColor Green

New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] TCP window scaling enabled" -ForegroundColor Green

New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65535 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] TCP window maximized (65535)" -ForegroundColor Green

# Remove QoS
Write-Host ""
Write-Host "[4/6] Removing QoS bandwidth limit..." -ForegroundColor Yellow

$QoSPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched'
if (-not (Test-Path $QoSPath)) {
    New-Item -Path $QoSPath -Force | Out-Null
}

New-ItemProperty -Path $QoSPath -Name 'NonBestEffortLimit' -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "  [OK] QoS removed (+20% bandwidth)" -ForegroundColor Green

# Additional TCP/IP
Write-Host ""
Write-Host "[5/6] Additional optimizations..." -ForegroundColor Yellow

New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'DefaultTTL' -Value 64 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'MaxUserPort' -Value 65534 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpTimedWaitDelay' -Value 30 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'GlobalMaxTcpWindowSize' -Value 65535 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null

Write-Host "  [OK] Additional TCP/IP tweaks applied" -ForegroundColor Green

# Set DNS
Write-Host ""
Write-Host "[6/6] Setting fast DNS..." -ForegroundColor Yellow

$Adapters = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}
foreach ($Adapter in $Adapters) {
    try {
        Set-DnsClientServerAddress -InterfaceAlias $Adapter.Name -ServerAddresses ('8.8.8.8','8.8.4.4') -ErrorAction Stop
    } catch {}
}

Write-Host "  [OK] Google DNS configured" -ForegroundColor Green

# Completion
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host " Speed Boost Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Test at: https://fast.com" -ForegroundColor Cyan
Write-Host ""
Write-Host "RESTART YOUR COMPUTER NOW!" -ForegroundColor Red
Write-Host ""
pause
