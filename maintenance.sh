#!/bin/bash

# Linux Administration Toolkit - Automated Maintenance

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TEMP_DIR="$PROJECT_DIR/sample_Data/demo_temp"
REVIEW_DIR="$PROJECT_DIR/maintenance_review"
LOG_DIR="$PROJECT_DIR/logs"
REPORT_DIR="$PROJECT_DIR/reports"
ARCHIVE_DIR="$PROJECT_DIR/backups"

mkdir -p "$TEMP_DIR" "$REVIEW_DIR" "$LOG_DIR" "$REPORT_DIR" "$ARCHIVE_DIR"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
REPORT="$REPORT_DIR/maintenance_$TIMESTAMP.txt"

write_report() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$REPORT"
}

# Part A: Safe temporary file cleanup
cleanup_demo_files() {
    echo
    echo "========== TEMPORARY FILE SCAN =========="

    mapfile -d '' files < <(
        find "$TEMP_DIR" -maxdepth 1 -type f -print0
    )

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "No temporary files found."
        write_report "Cleanup scan: No files found."
        return
    fi

    echo "Files eligible for cleanup review:"
    printf '%s\n' "${files[@]}"

    echo
    echo "Total files found: ${#files[@]}"
    echo "Files will be moved to the review folder, not deleted."

    read -r -p "Do you want to continue? (y/n): " confirm

    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "Cleanup cancelled."
        write_report "Cleanup cancelled by user."
        return
    fi

    moved=0

    for file in "${files[@]}"; do
        filename="${file##*/}"
        destination="$REVIEW_DIR/$filename"

        if [[ -e "$destination" ]]; then
            destination="$REVIEW_DIR/${TIMESTAMP}_$filename"
        fi

        if mv -- "$file" "$destination"; then
            echo "Moved: $filename"
            ((moved++))
        else
            echo "Failed to move: $filename"
        fi
    done

    echo
    echo "Files moved to review folder: $moved"
    write_report "Cleanup completed. Files moved: $moved"
}

# Part B: Archive old project-generated logs
archive_old_logs() {
    echo
    echo "========== OLD LOG ARCHIVING =========="

    mapfile -d '' old_logs < <(
        find "$LOG_DIR" -maxdepth 1 -type f -name "*.log" -mtime +7 -print0
    )

    if [[ ${#old_logs[@]} -eq 0 ]]; then
        echo "No old logs eligible for archiving."
        write_report "Log archiving: No old logs found."
        return
    fi

    echo "Old logs found:"
    printf '%s\n' "${old_logs[@]}"

    archive="$ARCHIVE_DIR/old_logs_$TIMESTAMP.tar.gz"

    if tar -czf "$archive" -C "$LOG_DIR" \
        -- "${old_logs[@]##*/}"; then

        echo
        echo "Old logs archived successfully!"
        echo "Archive: $archive"

        # Remove original logs only after archive verification
        if tar -tzf "$archive" >/dev/null 2>&1; then
            for file in "${old_logs[@]}"; do
                rm -- "$file"
            done

            echo "Archive integrity verified."
            write_report "Old logs archived and verified: $archive"
        else
            echo "ERROR: Archive verification failed. Original logs retained."
            write_report "Log archiving failed: Integrity check failed."
        fi
    else
        echo "ERROR: Log archiving failed."
        write_report "Log archiving failed."
    fi
}

# Part C: Generate maintenance report
generate_report() {
    {
        echo "LINUX ADMINISTRATION TOOLKIT"
        echo "AUTOMATED MAINTENANCE REPORT"
        echo "========================================"
        echo "Date: $(date)"
        echo
        echo "Temporary Directory: $TEMP_DIR"
        echo "Review Directory: $REVIEW_DIR"
        echo "Log Directory: $LOG_DIR"
        echo
        echo "Remaining temporary files:"
        find "$TEMP_DIR" -maxdepth 1 -type f
        echo
        echo "Review folder contents:"
        find "$REVIEW_DIR" -maxdepth 1 -type f
        echo
        echo "Available log archives:"
        find "$ARCHIVE_DIR" -maxdepth 1 -name "old_logs_*.tar.gz"
        echo
        echo "Maintenance report generated successfully."
    } > "$REPORT"

    echo
    echo "Maintenance report saved!"
    echo "Location: $REPORT"
}

# Main menu
while true; do
    echo
    echo "=========================================="
    echo "       AUTOMATED MAINTENANCE TOOL"
    echo "=========================================="
    echo "1. Scan and Clean Demo Temporary Files"
    echo "2. Archive Old Project Logs"
    echo "3. Generate Maintenance Report"
    echo "4. Run All Maintenance Tasks"
    echo "5. Exit"
    echo "=========================================="

    read -r -p "Enter your choice: " choice

    case "$choice" in
        1) cleanup_demo_files ;;
        2) archive_old_logs ;;
        3) generate_report ;;
        4)
            cleanup_demo_files
            archive_old_logs
            generate_report
            ;;
        5)
            echo "Exiting Maintenance Module."
            break
            ;;
        *)
            echo "Invalid choice. Please try again."
            ;;
    esac
done
