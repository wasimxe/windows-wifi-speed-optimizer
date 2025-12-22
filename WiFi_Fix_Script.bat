@echo off
echo ============================================
echo   WiFi Connectivity Fix Script
echo   Run this as Administrator!
echo ============================================
echo.

echo [1/6] Resetting Winsock catalog...
netsh winsock reset

echo.
echo [2/6] Resetting TCP/IP stack...
netsh int ip reset

echo.
echo [3/6] Flushing DNS cache...
ipconfig /flushdns

echo.
echo [4/6] Optimizing WiFi adapter settings...
powershell -Command "Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Roaming Aggressiveness' -DisplayValue '3. Medium'" 2>nul
if %errorlevel%==0 (echo    - Roaming Aggressiveness: Set to Medium) else (echo    - Roaming Aggressiveness: Failed - may need manual change)

powershell -Command "Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName '802.11n Channel Width for band 2.4' -DisplayValue 'Auto'" 2>nul
if %errorlevel%==0 (echo    - Channel Width 2.4GHz: Set to Auto) else (echo    - Channel Width 2.4GHz: Failed - may need manual change)

echo.
echo [5/6] Disabling power saving on WiFi adapter...
powershell -Command "$adapter = Get-NetAdapter -Name 'WiFi'; Disable-NetAdapterPowerManagement -Name 'WiFi' -ErrorAction SilentlyContinue" 2>nul
powershell -Command "Set-NetAdapterAdvancedProperty -Name 'WiFi' -DisplayName 'Sleep on WoWLAN Disconnect' -DisplayValue 'Disabled'" 2>nul
echo    - Power management settings updated

echo.
echo [6/6] Restarting WiFi adapter...
netsh interface set interface "WiFi" disable
timeout /t 3 /nobreak >nul
netsh interface set interface "WiFi" enable

echo.
echo ============================================
echo   SCRIPT COMPLETE!
echo ============================================
echo.
echo IMPORTANT: You must RESTART your computer
echo for all changes to take effect.
echo.
echo After restart, also do these manual steps:
echo.
echo 1. UPDATE DRIVER (Critical!):
echo    - Visit: intel.com/download/17049
echo    - Download latest driver for Intel Centrino Advanced-N 6235
echo    - Or use Intel Driver Support Assistant
echo.
echo 2. ROUTER SETTINGS (Recommended):
echo    - Open browser, go to: 192.168.0.1
echo    - Login to router admin panel
echo    - Change 2.4GHz channel to 1 or 11
echo    - Enable 5GHz band if available
echo.
pause
