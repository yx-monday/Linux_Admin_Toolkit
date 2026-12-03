#!/bin/bash

# Linux Administration Toolkit - Process, Service and Disk Analysis

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
REPORT="$REPORT_DIR/system_analysis_$TIMESTAMP.txt"

# Part A: Process Monitoring
process_monitor() {
    echo
    echo "========== RUNNING PROCESSES =========="

    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 16

    echo
    echo "========== TOP 5 CPU CONSUMING PROCESSES =========="

    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6

    echo
    read -r -p "Enter process name to search: " process_name

    if [[ -z "$process_name" ]]; then
        echo "No process name entered."
        return
    fi

    echo
    echo "========== PROCESS SEARCH RESULT =========="

    if ps -eo pid,user,comm,%cpu,%mem | awk -v name="$process_name" '
        NR == 1 {print; next}
        tolower($3) ~ tolower(name) {print; found=1}
        END {if (!found) exit 1}
    '; then
        echo "Process search completed."
    else
        echo "Process not found: $process_name"
    fi
}

# Part B: Service Monitoring
service_monitor() {
    echo
    echo "========== SERVICE MONITORING =========="

    read -r -p "Enter service name (example: cron): " service_name

    if [[ -z "$service_name" ]]; then
        echo "Service name cannot be empty."
        return
    fi

    if ! command -v systemctl >/dev/null 2>&1; then
        echo "Service Status: UNAVAILABLE"
        echo "systemctl is not supported on this platform."
        return
    fi

    status=$(systemctl is-active "$service_name" 2>/dev/null || true)

    case "$status" in
        active)
            echo "Service Status: ACTIVE"
            ;;
        inactive)
            echo "Service Status: INACTIVE"
            ;;
        failed)
            echo "Service Status: FAILED"
            ;;
        *)
            echo "Service Status: UNAVAILABLE"
            ;;
    esac

    echo "Service Name: $service_name"
}

# Part C: Disk Analysis
disk_monitor() {
    echo
    echo "========== DISK UTILIZATION =========="

    read -r -p "Enter directory to analyse (default: project folder): " target
    target="${target:-$PROJECT_DIR}"

    if [[ "$target" != /* ]]; then
        target="$PROJECT_DIR/$target"
    fi

    if [[ ! -d "$target" ]]; then
        echo "ERROR: Directory does not exist."
        return
    fi

    echo
    echo "Disk Usage:"
    df -hP "$target"

    usage=$(df -P "$target" | awk 'NR==2 {gsub(/%/,"",$5); print $5}')

    echo
    echo "Disk Usage Percentage: $usage%"

    if (( usage >= 80 )); then
        echo "WARNING: Disk usage is above 80%."
    else
        echo "Disk Status: NORMAL"
    fi

    echo
    echo "========== LARGEST FILES AND DIRECTORIES =========="

    du -ah "$target" 2>/dev/null | sort -hr | head -n 10
}

# Save system analysis report
generate_report() {
    {
        echo "LINUX ADMINISTRATION TOOLKIT"
        echo "SYSTEM ANALYSIS REPORT"
        echo "Date: $(date)"
        echo "========================================"

        echo
        echo "RUNNING PROCESSES"
        ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 16

        echo
        echo "DISK UTILIZATION"
        df -hP "$PROJECT_DIR"

        echo
        echo "LARGEST PROJECT FILES AND DIRECTORIES"
        du -ah "$PROJECT_DIR" 2>/dev/null | sort -hr | head -n 10

        echo
        echo "Report generated successfully."
    } > "$REPORT"

    echo
    echo "System analysis report saved!"
    echo "Location: $REPORT"
}

# Main Menu
while true; do
    echo
    echo "=========================================="
    echo "       SYSTEM ANALYSIS TOOLKIT"
    echo "=========================================="
    echo "1. Process Monitoring"
    echo "2. Service Monitoring"
    echo "3. Disk Utilization Analysis"
    echo "4. Generate System Analysis Report"
    echo "5. Exit"
    echo "=========================================="

    read -r -p "Enter your choice: " choice

    case "$choice" in
        1) process_monitor ;;
        2) service_monitor ;;
        3) disk_monitor ;;
        4) generate_report ;;
        5) echo "Exiting System Analysis Module."; break ;;
        *) echo "Invalid choice. Please try again." ;;
    esac
done
