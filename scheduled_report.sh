#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
REPORT="$REPORT_DIR/scheduled_maintenance_$TIMESTAMP.txt"

{
    echo "LINUX ADMINISTRATION TOOLKIT"
    echo "SCHEDULED MAINTENANCE REPORT"
    echo "Date: $(date)"
    echo "================================"

    echo
    echo "Project Disk Usage:"
    df -h "$PROJECT_DIR"

    echo
    echo "Temporary Folder Status:"
    find "$PROJECT_DIR/sample_Data/demo_temp" -maxdepth 1 -type f

    echo
    echo "Scheduled report completed successfully."
} > "$REPORT"

echo "Scheduled report generated: $REPORT"
