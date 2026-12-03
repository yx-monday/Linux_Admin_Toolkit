#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"
LOG_DIR="$PROJECT_DIR/logs"

mkdir -p "$REPORT_DIR" "$LOG_DIR"

generate_complete_report() {
    local report_file="$REPORT_DIR/complete_system_report_$(date +%Y%m%d_%H%M%S).txt"

    {
        echo "=========================================="
        echo "       COMPLETE SYSTEM REPORT"
        echo "=========================================="
        echo "Generated on: $(date)"
        echo "Hostname: $(hostname)"
        echo
        echo "---------- SYSTEM INFORMATION ----------"
        uname -a
        echo
        echo "---------- UPTIME ----------"
        uptime
        echo
        echo "---------- MEMORY USAGE ----------"
        free -h
        echo
        echo "---------- DISK USAGE ----------"
        df -h
        echo
        echo "---------- TOP 10 PROCESSES ----------"
        ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 11
        echo
        echo "---------- PROJECT LOG FILES ----------"
        find "$LOG_DIR" -maxdepth 1 -type f -printf '%f\n'
        echo
        echo "=========================================="
        echo "          END OF REPORT"
        echo "=========================================="
    } > "$report_file"

    echo
    echo "Complete system report generated successfully!"
    echo "Saved at: $report_file"
}

view_reports_logs() {
    echo
    echo "========== PROJECT REPORTS =========="
    if compgen -G "$REPORT_DIR/*" > /dev/null; then
        ls -lh "$REPORT_DIR"
    else
        echo "No reports available."
    fi

    echo
    echo "========== PROJECT LOGS =========="
    if compgen -G "$LOG_DIR/*" > /dev/null; then
        ls -lh "$LOG_DIR"
    else
        echo "No logs available."
    fi
}

while true
do
    echo
    echo "=========================================="
    echo "       LINUX ADMINISTRATION TOOLKIT"
    echo "=========================================="
    echo "1. File Backup and Restoration"
    echo "2. System Monitoring Dashboard"
    echo "3. Log File Analysis"
    echo "4. Process, Service and Disk Analysis"
    echo "5. Automated System Maintenance"
    echo "6. Generate Complete System Report"
    echo "7. View Reports and Logs"
    echo "8. Exit"
    echo "=========================================="

    read -rp "Enter your choice [1-8]: " choice

    case "$choice" in
        1)
            bash "$PROJECT_DIR/backup.sh"
            ;;
        2)
            bash "$PROJECT_DIR/monitor.sh"
            ;;
        3)
            bash "$PROJECT_DIR/log_analyzer.sh"
            ;;
        4)
            bash "$PROJECT_DIR/process_monitor.sh"
            ;;
        5)
            bash "$PROJECT_DIR/maintenance.sh"
            ;;
        6)
            generate_complete_report
            ;;
        7)
            view_reports_logs
            ;;
        8)
            echo "Exiting Linux Administration Toolkit. Goodbye!"
            break
            ;;
        *)
            echo "Invalid choice! Please enter a number between 1 and 8."
            ;;
    esac

    echo
    read -rp "Press Enter to return to the main dashboard..."
done
