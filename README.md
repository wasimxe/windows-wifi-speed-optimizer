# Network Stability & Speed Fix

Fixes unstable internet (speed jumping from 3KB to 3MB) and optimizes network performance for Android hotspot + Windows.

## Problem Solved
- Internet speed fluctuating wildly (3KB/s to 3MB/s)
- WiFi/Hotspot disconnections
- High latency variance (46ms to 253ms)
- Packet loss

## Results After Fix
- Stable speed (~270 KB/s consistent)
- Latency: 175-199ms (stable)
- Packet loss: 0%
- Speed variance: ~5%

---

## Phone Setup (Rooted Android with Magisk)

### Method 1: Add to Existing Magisk Module

1. Connect phone via ADB
2. Push the service.sh file:
   ```
   adb push magisk_module/service.sh /sdcard/
   ```
3. Copy to your module folder:
   ```
   adb shell "su -c 'cp /sdcard/service.sh /data/adb/modules/YOUR_MODULE_NAME/service.sh'"
   adb shell "su -c 'chmod 755 /data/adb/modules/YOUR_MODULE_NAME/service.sh'"
   ```
4. Reboot phone

### Method 2: Create New Magisk Module

1. Create a ZIP file containing:
   ```
   network_fix.zip
   ├── META-INF/
   │   └── com/
   │       └── google/
   │           └── android/
   │               ├── update-binary
   │               └── updater-script
   ├── module.prop
   └── service.sh
   ```

2. For `META-INF/com/google/android/update-binary`, use standard Magisk installer script
3. For `updater-script`, just add: `#MAGISK`
4. Install via Magisk app

### Method 3: Manual (Temporary - until reboot)

Run via ADB:
```bash
adb shell "su -c 'sh /sdcard/service.sh'"
```

---

## Disable Conflicting Scripts (Important!)

If you have other "network fix" scripts running, they may conflict. Disable them:

```bash
adb push disable_conflicting_scripts.sh /sdcard/
adb shell "su -c 'sh /sdcard/disable_conflicting_scripts.sh'"
```

Scripts that cause problems (if present):
- `connection-watchdog.sh` - Flushes NAT tables aggressively
- `hotspot-monitor.sh` - Restarts hotspot unnecessarily
- `aggressive_hotspot_keeper.sh` - Conflicts with other scripts

---

## Windows Setup

1. Right-click `windows/optimize_network.bat`
2. Select **"Run as administrator"**
3. Restart computer

### What it does:
- Enables ECN (Explicit Congestion Notification)
- Enables TCP timestamps
- Disables WiFi power management
- Sets WiFi adapter to maximum performance
- Optimizes DNS caching

---

## Files

```
network_stability_fix/
├── README.md                      # This file
├── disable_conflicting_scripts.sh # Disables problematic scripts
├── magisk_module/
│   ├── module.prop               # Magisk module properties
│   └── service.sh                # Main fix script (runs on boot)
└── windows/
    └── optimize_network.bat      # Windows optimization script
```

---

## Technical Details

### Phone Optimizations
| Setting | Before | After |
|---------|--------|-------|
| TCP buffers | 1MB | 16MB |
| Congestion control | cubic | BBR |
| TCP Fast Open | off | on |
| WiFi power save | on | off |
| IMPS/BMPS | enabled | disabled |
| Conntrack max | 32768 | 65536 |

### Windows Optimizations
| Setting | Before | After |
|---------|--------|-------|
| ECN | disabled | enabled |
| Timestamps | disabled | enabled |
| RSC | enabled | enabled |
| WiFi power mgmt | on | off |

---

## Troubleshooting

**Speed still unstable?**
- Check for other network scripts: `adb shell "su -c 'ls /data/adb/service.d/'"`
- Disable any with "hotspot", "watchdog", "network" in the name

**Script not running on boot?**
- Verify module is enabled: `adb shell "su -c 'ls /data/adb/modules/'"`
- Check logs: `adb shell "su -c 'logcat -d | grep NetworkFix'"`

**Windows changes not applied?**
- Make sure you ran as Administrator
- Restart computer after running the script
