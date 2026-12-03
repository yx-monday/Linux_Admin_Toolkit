#!/bin/bash

# Linux Administration Toolkit - Backup and Restoration

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$PROJECT_DIR/backups"
RESTORE_DIR="$PROJECT_DIR/restored"
LOG_FILE="$PROJECT_DIR/logs/backup_restore.log"

mkdir -p "$BACKUP_DIR" "$RESTORE_DIR" "$(dirname "$LOG_FILE")"

log_activity() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

create_backup() {
    echo
    echo "========== CREATE BACKUP =========="

    read -r -p "Enter source directory (default: sample_data/StudentFiles): " source_dir
    source_dir="${source_dir:-sample_data/StudentFiles}"

    if [[ "$source_dir" != /* ]]; then
        source_dir="$PROJECT_DIR/$source_dir"
    fi

    if [[ ! -d "$source_dir" || ! -r "$source_dir" ]]; then
        echo "ERROR: Source directory does not exist or is not readable."
        log_activity "BACKUP FAILED - Invalid source directory"
        return
    fi

    read -r -p "Enter backup destination (default: backups): " destination
    destination="${destination:-$BACKUP_DIR}"

    if [[ "$destination" != /* ]]; then
        destination="$PROJECT_DIR/$destination"
    fi

    if ! mkdir -p "$destination"; then
        echo "ERROR: Cannot create backup destination."
        log_activity "BACKUP FAILED - Destination unavailable"
        return
    fi

    timestamp=$(date '+%Y%m%d_%H%M%S')
    archive="$destination/$(basename "$source_dir")_$timestamp.tar.gz"

    if tar -czf "$archive" -C "$(dirname "$source_dir")" "$(basename "$source_dir")"; then
        if tar -tzf "$archive" >/dev/null 2>&1; then
            echo
            echo "BACKUP SUCCESSFUL!"
            echo "Archive: $archive"
            echo "Created: $(date)"
            echo "Integrity: Verified"
            log_activity "BACKUP SUCCESS - $archive"
        else
            echo "ERROR: Archive integrity verification failed."
            log_activity "BACKUP FAILED - Integrity check failed"
        fi
    else
        echo "ERROR: Backup creation failed."
        log_activity "BACKUP FAILED - tar command error"
    fi
}

restore_backup() {
    echo
    echo "========== RESTORE BACKUP =========="

    mapfile -t archives < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name "*.tar.gz" | sort)

    if [[ ${#archives[@]} -eq 0 ]]; then
        echo "No backup archives found."
        return
    fi

    echo "Available backups:"
    for i in "${!archives[@]}"; do
        echo "$((i+1)). ${archives[$i]##*/}"
    done

    read -r -p "Select archive number: " choice

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#archives[@]} )); then
        echo "ERROR: Invalid selection."
        log_activity "RESTORE FAILED - Invalid selection"
        return
    fi

    archive="${archives[$((choice-1))]}"

    if ! tar -tzf "$archive" >/dev/null 2>&1; then
        echo "ERROR: Archive is invalid or corrupted."
        log_activity "RESTORE FAILED - Invalid archive"
        return
    fi

    read -r -p "Enter output folder (default: restored): " output
    output="${output:-$RESTORE_DIR}"

    if [[ "$output" != /* ]]; then
        output="$PROJECT_DIR/$output"
    fi

    timestamp=$(date '+%Y%m%d_%H%M%S')
    restore_path="$output/restore_$timestamp"

    if [[ -e "$restore_path" ]]; then
        restore_path="${restore_path}_$$"
    fi

    if mkdir -p "$restore_path" && tar -xzf "$archive" -C "$restore_path"; then
        echo
        echo "RESTORATION SUCCESSFUL!"
        echo "Restored to: $restore_path"
        echo "Restored contents:"
        find "$restore_path" -type f
        log_activity "RESTORE SUCCESS - $archive to $restore_path"
    else
        echo "ERROR: Restoration failed."
        log_activity "RESTORE FAILED - Extraction error"
    fi
}

while true; do
    echo
    echo "======================================"
    echo "       FILE BACKUP & RESTORATION"
    echo "======================================"
    echo "1. Create Backup"
    echo "2. Restore Backup"
    echo "3. View Backup Archives"
    echo "4. Exit"
    echo "======================================"

    read -r -p "Enter your choice: " choice

    case "$choice" in
        1) create_backup ;;
        2) restore_backup ;;
        3) ls -lh "$BACKUP_DIR" ;;
        4) echo "Exiting Backup Module."; break ;;
        *) echo "Invalid choice. Please try again." ;;
    esac
done
