#!/bin/bash

# Linux Administration Toolkit - System Monitoring Dashboard

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to calculate CPU utilization
get_cpu_usage() {
    read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
    idle1=$((idle + iowait))
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
    idle2=$((idle + iowait))
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

    total_diff=$((total2 - total1))
    idle_diff=$((idle2 - idle1))

    if (( total_diff > 0 )); then
        awk -v t="$total_diff" -v i="$idle_diff" \
        'BEGIN {printf "%.2f", (t-i)*100/t}'
    else
        echo "0.00"
    fi
}

# Get CPU usage
CPU_USAGE=$(get_cpu_usage)

# Get memory information
read -r MEM_TOTAL MEM_USED MEM_AVAILABLE < <(
    free -b | awk '/^Mem:/ {print $2, $3, $7}'
)

MEM_PERCENT=$(awk -v u="$MEM_USED" -v t="$MEM_TOTAL" \
    'BEGIN {if(t>0) printf "%.2f",u*100/t; else print 0}')

# Get disk information
read -r DISK_TOTAL DISK_USED DISK_AVAILABLE DISK_PERCENT < <(
    df -hP "$PROJECT_DIR" | awk 'NR==2 {print $2, $3, $4, $5}'
)

DISK_PERCENT=${DISK_PERCENT%\%}

# Get system information
HOSTNAME=$(hostname)
KERNEL=$(uname -r)
UPTIME=$(uptime -p)

# Display dashboard
clear

echo "================================================"
echo "          LINUX SYSTEM MONITOR"
echo "================================================"

echo
echo "SYSTEM INFORMATION"
echo "Hostname          : $HOSTNAME"
echo "Kernel Version    : $KERNEL"
echo "Uptime            : $UPTIME"

echo
echo "RESOURCE UTILIZATION"
echo "CPU Usage         : $CPU_USAGE%"
echo "Memory Total      : $(numfmt --to=iec --suffix=B "$MEM_TOTAL")"
echo "Memory Used       : $(numfmt --to=iec --suffix=B "$MEM_USED")"
echo "Memory Available  : $(numfmt --to=iec --suffix=B "$MEM_AVAILABLE")"
echo "Memory Usage      : $MEM_PERCENT%"
echo "Disk Total        : $DISK_TOTAL"
echo "Disk Used         : $DISK_USED"
echo "Disk Available    : $DISK_AVAILABLE"
echo "Disk Usage        : $DISK_PERCENT%"

echo
echo "RESOURCE WARNINGS"
warning_count=0

if awk -v v="$CPU_USAGE" 'BEGIN {exit !(v >= 80)}'; then
    echo "WARNING: CPU usage is above 80%."
    ((warning_count++))
fi

if awk -v v="$MEM_PERCENT" 'BEGIN {exit !(v >= 80)}'; then
    echo "WARNING: Memory usage is above 80%."
    ((warning_count++))
fi

if (( DISK_PERCENT >= 80 )); then
    echo "WARNING: Disk usage is above 80%."
    ((warning_count++))
fi

if (( warning_count == 0 )); then
    echo "Overall Status: NORMAL"
else
    echo "Overall Status: WARNING"
fi

echo
echo "================================================"
echo "          MONITORING COMPLETED"
echo "================================================"
