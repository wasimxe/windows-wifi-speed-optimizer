#!/system/bin/sh
# Run this via ADB: adb shell "su -c 'sh /sdcard/disable_conflicting_scripts.sh'"
# This disables aggressive network "fix" scripts that actually cause instability

echo "Disabling conflicting network scripts..."

# Kill running watchdog/monitor processes
pkill -f connection-watchdog 2>/dev/null
pkill -f hotspot-monitor 2>/dev/null
pkill -f aggressive_hotspot 2>/dev/null

# Disable scripts in /data/local/tmp
for script in connection-watchdog hotspot-monitor hotspot-monitor-v2 aggressive_hotspot_keeper; do
    if [ -f "/data/local/tmp/${script}.sh" ]; then
        mv "/data/local/tmp/${script}.sh" "/data/local/tmp/${script}.sh.disabled"
        echo "Disabled: ${script}.sh"
    fi
done

# Disable startup scripts in service.d
for script in 94-start-hotspot-monitor 96-start-watchdog; do
    if [ -f "/data/adb/service.d/${script}.sh" ]; then
        mv "/data/adb/service.d/${script}.sh" "/data/adb/service.d/${script}.sh.disabled"
        echo "Disabled: ${script}.sh"
    fi
done

echo "Done! Conflicting scripts disabled."
