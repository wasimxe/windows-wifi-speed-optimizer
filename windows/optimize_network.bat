@echo off
REM Windows Network Speed Optimization Script
REM Run as Administrator (right-click -> Run as administrator)

echo ========================================
echo Windows Network Speed Optimizer
echo ========================================
echo.

REM Check for admin privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This script requires Administrator privileges!
    echo Right-click and select "Run as administrator"
    pause
    exit /b 1
)

echo Applying TCP optimizations...

REM Enable ECN (Explicit Congestion Notification)
netsh int tcp set global ecncapability=enabled

REM Enable TCP timestamps
netsh int tcp set global timestamps=enabled

REM Enable Receive Side Coalescing
netsh int tcp set global rsc=enabled

REM Set Initial RTO to minimum
netsh int tcp set global initialRto=1000

REM Enable Direct Cache Access
netsh int tcp set global dca=enabled 2>nul

REM Disable Nagle's algorithm delay (faster response)
netsh int tcp set global nonsackrttresiliency=disabled 2>nul

echo.
echo Applying WiFi adapter optimizations...

REM Disable WiFi power management
powershell -Command "Get-NetAdapter -Name 'WiFi' -ErrorAction SilentlyContinue | Set-NetAdapterPowerManagement -WakeOnMagicPacket Disabled -WakeOnPattern Disabled -DeviceSleepOnDisconnect Disabled -ErrorAction SilentlyContinue"

REM Disable flow control on WiFi
powershell -Command "Get-NetAdapterAdvancedProperty -Name 'WiFi' -RegistryKeyword '*FlowControl' -ErrorAction SilentlyContinue | Set-NetAdapterAdvancedProperty -RegistryValue 0 -ErrorAction SilentlyContinue"

REM Maximize throughput
powershell -Command "Get-NetAdapterAdvancedProperty -Name 'WiFi' -RegistryKeyword '*ReceiveBuffers' -ErrorAction SilentlyContinue | Set-NetAdapterAdvancedProperty -RegistryValue 512 -ErrorAction SilentlyContinue"
powershell -Command "Get-NetAdapterAdvancedProperty -Name 'WiFi' -RegistryKeyword '*TransmitBuffers' -ErrorAction SilentlyContinue | Set-NetAdapterAdvancedProperty -RegistryValue 512 -ErrorAction SilentlyContinue"

echo.
echo Applying power plan optimizations...

REM Set wireless adapter to maximum performance
powercfg /setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0
powercfg /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0
powercfg /setactive SCHEME_CURRENT

echo.
echo Optimizing DNS cache...

REM Increase DNS cache size
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" /v MaxCacheEntryTtlLimit /t REG_DWORD /d 86400 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" /v MaxNegativeCacheTtl /t REG_DWORD /d 5 /f >nul

echo.
echo Flushing DNS cache...
ipconfig /flushdns >nul

echo.
echo ========================================
echo Optimization Complete!
echo ========================================
echo.
echo Current TCP Settings:
netsh int tcp show global

echo.
echo Restart your computer for all changes to take effect.
echo.
pause
