#!/system/bin/sh
# Network Stability & Speed Fix for Android
# Place this in /data/adb/modules/[your_module]/service.sh

MODDIR=${0%/*}

# Wait for system to be ready
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 1
done

# ========== WiFi/Hotspot Stability Fixes ==========

# Disable WiFi sleep policy (never sleep)
settings put global wifi_sleep_policy 2

# Disable hotspot auto-timeout
settings put global soft_ap_timeout_enabled 0

# Enable tether hardware offload for better performance
settings put global tether_offload_disabled 0

# Apply WiFi power saving fixes to config
WIFI_CFG="/data/vendor/wifi/WCNSS_qcom_cfg.ini"
if [ -f "$WIFI_CFG" ]; then
    # Disable IMPS (Idle Mode Power Save)
    sed -i 's/gEnableImps=1/gEnableImps=0/g' "$WIFI_CFG"
    # Disable BMPS (Beacon Mode Power Save)
    sed -i 's/gEnableBmps=1/gEnableBmps=0/g' "$WIFI_CFG"
    # Disable suspend/deep sleep
    sed -i 's/gEnableSuspend=3/gEnableSuspend=0/g' "$WIFI_CFG"
    # Disable data inactivity timeout
    sed -i 's/gDataInactivityTimeout=200/gDataInactivityTimeout=0/g' "$WIFI_CFG"
    # Enable RX wakelock (5 minutes)
    sed -i 's/rx_wakelock_timeout=0/rx_wakelock_timeout=300000/g' "$WIFI_CFG"
    # Disable power save offload
    sed -i 's/gEnablePowerSaveOffload=2/gEnablePowerSaveOffload=0/g' "$WIFI_CFG"
fi

# Set WiFi interface to high performance mode
iw dev wlan0 set power_save off 2>/dev/null

# Keep mobile data always active
settings put global mobile_data_always_on 1

# Disable adaptive battery for network stability
settings put global adaptive_battery_management_enabled 0

log -t NetworkFix "WiFi stability fixes applied"

# ========== TCP/Network Speed Optimizations ==========

# Optimize TCP buffers (16MB max for high throughput)
echo 4096 87380 16777216 > /proc/sys/net/ipv4/tcp_wmem
echo 4096 87380 16777216 > /proc/sys/net/ipv4/tcp_rmem
echo 16777216 > /proc/sys/net/core/wmem_max
echo 16777216 > /proc/sys/net/core/rmem_max
echo 16777216 > /proc/sys/net/core/wmem_default
echo 16777216 > /proc/sys/net/core/rmem_default

# Enable BBR congestion control (best for mobile)
echo bbr > /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null

# TCP performance tuning
echo 1 > /proc/sys/net/ipv4/tcp_low_latency
echo 1 > /proc/sys/net/ipv4/tcp_timestamps
echo 1 > /proc/sys/net/ipv4/tcp_sack
echo 3 > /proc/sys/net/ipv4/tcp_fastopen
echo 2 > /proc/sys/net/ipv4/tcp_syn_retries
echo 2 > /proc/sys/net/ipv4/tcp_synack_retries
echo 10 > /proc/sys/net/ipv4/tcp_fin_timeout
echo 1 > /proc/sys/net/ipv4/tcp_tw_reuse

# IP forwarding and hotspot optimization
echo 1 > /proc/sys/net/ipv4/ip_forward
echo 0 > /proc/sys/net/ipv4/conf/all/rp_filter
echo 0 > /proc/sys/net/ipv4/conf/default/rp_filter

# Conntrack optimization
echo 65536 > /proc/sys/net/netfilter/nf_conntrack_max
echo 600 > /proc/sys/net/netfilter/nf_conntrack_tcp_timeout_established 2>/dev/null

# Core network buffers
echo 1000 > /proc/sys/net/core/netdev_budget 2>/dev/null

# MSS clamping for hotspot (prevents fragmentation)
sleep 5
iptables -t mangle -F 2>/dev/null
iptables -t mangle -A FORWARD -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu
iptables -t mangle -A POSTROUTING -o rmnet+ -p tcp -m tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu

log -t NetworkFix "TCP speed optimizations applied"
