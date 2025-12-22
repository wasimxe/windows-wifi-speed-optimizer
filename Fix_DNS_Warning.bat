@echo off
echo ============================================
echo   Fix Global Wi-Fi DNS Warning
echo   Run this as Administrator!
echo ============================================
echo.

echo [1/3] Removing global Wi-Fi DNS settings from registry...
reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WcmSvc\wifinetworkmanager\config" /f 2>nul
reg delete "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Dnscache\InterfaceSpecificParameters" /f 2>nul

echo.
echo [2/3] Resetting WiFi adapter DNS to DHCP...
netsh interface ip set dns name="WiFi" source=dhcp

echo.
echo [3/3] Flushing DNS cache...
ipconfig /flushdns

echo.
echo ============================================
echo   DONE!
echo ============================================
echo.
echo Please close and reopen Settings to verify
echo the red warning is gone.
echo.
pause
