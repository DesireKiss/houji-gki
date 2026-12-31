#!/system/bin/sh
# Place in /data/adb/service.d/95_memcomp_mglru.sh (chmod 755)
# Re-enables MGLRU after HyperOS boot scripts set /sys/kernel/mm/lru_gen/enabled to 0x0000

LOG=/data/local/tmp/memcomp_mglru.log
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 120 ]; do
    sleep 1
    i=$((i + 1))
done
sleep 10

{
    echo "time=$(date '+%Y-%m-%dT%H:%M:%S%z') uid=$(id -u)"
    if [ -w /sys/kernel/mm/lru_gen/enabled ]; then
        echo 0x3 > /sys/kernel/mm/lru_gen/enabled
    fi
    echo "uname=$(uname -r)"
    echo "lru_gen=$(cat /sys/kernel/mm/lru_gen/enabled 2>/dev/null)"
    echo "compressor=$(cat /sys/kernel/mm/memcomp/compressor 2>/dev/null)"
    echo "tcp_cc=$(cat /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null)"
    echo "qdisc=$(cat /proc/sys/net/core/default_qdisc 2>/dev/null)"
    if [ -r /sys/kernel/mm/memcomp/sddc ]; then
        echo "sddc:"
        cat /sys/kernel/mm/memcomp/sddc
    fi
} > "$LOG" 2>&1
