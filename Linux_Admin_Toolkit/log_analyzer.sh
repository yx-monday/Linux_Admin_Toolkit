#!/bin/bash

# Linux Administration Toolkit - Log File Analyzer

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

echo
echo "========================================"
echo "          LOG FILE ANALYZER"
echo "========================================"

read -r -p "Enter log file path (default: sample_Data/sample_log.txt): " LOG_FILE

LOG_FILE="${LOG_FILE:-sample_Data/sample_log.txt}"

# Convert relative path into absolute path
if [[ "$LOG_FILE" != /* ]]; then
    LOG_FILE="$PROJECT_DIR/$LOG_FILE"
fi

# Check whether file exists
if [[ ! -f "$LOG_FILE" ]]; then
    echo "ERROR: Log file does not exist."
    exit 1
fi

# Check readability
if [[ ! -r "$LOG_FILE" ]]; then
    echo "ERROR: Log file is not readable."
    exit 1
fi

# Count errors and warnings
ERROR_COUNT=$(grep -ic "error" "$LOG_FILE" || true)
WARNING_COUNT=$(grep -ic "warning" "$LOG_FILE" || true)

TOTAL_COUNT=$((ERROR_COUNT + WARNING_COUNT))

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
REPORT_FILE="$REPORT_DIR/log_report_$TIMESTAMP.txt"

# Display results
echo
echo "========== LOG ANALYSIS RESULT =========="
echo "File Name       : ${LOG_FILE##*/}"
echo "Total Lines     : $(wc -l < "$LOG_FILE")"
echo "Error Count     : $ERROR_COUNT"
echo "Warning Count   : $WARNING_COUNT"
echo "Total Matches   : $TOTAL_COUNT"

echo
echo "========== RECENT MATCHING ENTRIES =========="

if (( TOTAL_COUNT > 0 )); then
    grep -iE "error|warning" "$LOG_FILE" | tail -n 10
else
    echo "No error or warning entries found."
fi

# Generate report
{
    echo "LINUX ADMINISTRATION TOOLKIT"
    echo "LOG FILE ANALYSIS REPORT"
    echo "========================================"
    echo "Date: $(date)"
    echo "File: $LOG_FILE"
    echo "Total Lines: $(wc -l < "$LOG_FILE")"
    echo "Error Count: $ERROR_COUNT"
    echo "Warning Count: $WARNING_COUNT"
    echo "Total Matches: $TOTAL_COUNT"
    echo
    echo "RECENT MATCHING ENTRIES"
    echo "----------------------------------------"

    if (( TOTAL_COUNT > 0 )); then
        grep -iE "error|warning" "$LOG_FILE" | tail -n 10
    else
        echo "No matching entries found."
    fi

    echo
    echo "Analysis completed successfully."
} > "$REPORT_FILE"

echo
echo "Report generated successfully!"
echo "Report Location: $REPORT_FILE"
echo "========================================"
