#!/bin/bash

# Stop on unexpected command failure
set -e

# Define project directories
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

SOURCE_DIR="$PROJECT_DIR/data/backup_test"
BACKUP_DIR="$PROJECT_DIR/backups"

RESTORE_DIR="$PROJECT_DIR/data/restore_test"

create_backup() {

# Check if the source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    echo "[ERROR] Source directory not found."
    exit 1
fi

# Create the backup directory
mkdir -p "$BACKUP_DIR"

# Generate a timestamp
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

# Create a unique backup directory
BACKUP_RUN_DIR=$(mktemp -d "$BACKUP_DIR/backup_${TIMESTAMP}_XXXXXX")

# Define the backup file
BACKUP_FILE="$BACKUP_RUN_DIR/backup.tar.gz"

echo "Automated Backup System"

echo "Source directory: $SOURCE_DIR"
echo "Creating backup..."

# Create the compressed backup
if tar -czf "$BACKUP_FILE" \
    -C "$(dirname "$SOURCE_DIR")" \
    "$(basename "$SOURCE_DIR")"; then

    echo "[OK] Backup created successfully."
    echo "Backup location: $BACKUP_FILE"

else
    echo "[ERROR] Backup failed."
    exit 1
fi

# Display backup size
echo "Backup size:"
ls -lh "$BACKUP_FILE"

# Display archive contents
echo "Backup contents:"
tar -tzf "$BACKUP_FILE"

echo "Backup operation completed."
}
# List available backup archives
list_backups() {

    echo "Available backups:"

    if [ ! -d "$BACKUP_DIR" ]; then
        echo "[INFO] No backup directory found."
        return 0
    fi

    find "$BACKUP_DIR" -type f -name "*.tar.gz"
}

# Restore a selected backup archive
restore_backup() {
    local ARCHIVE="${1:-}"

    if [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
        echo "[ERROR] Backup file not found."
        return 1
    fi

    if ! tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
        echo "[ERROR] Invalid or corrupted archive."
        return 1
    fi

    # Validate every archive member before extraction.
    python3 - "$ARCHIVE" <<'PY'
import sys
import tarfile
import posixpath

archive = sys.argv[1]

try:
    with tarfile.open(archive, "r:gz") as tar:
        for member in tar.getmembers():
            name = member.name

            if not name or name.startswith("/"):
                raise ValueError("Absolute or empty path")

            normalized = posixpath.normpath(name)

            if normalized == ".." or normalized.startswith("../"):
                raise ValueError("Path traversal detected")

            if normalized != "backup_test" and not normalized.startswith("backup_test/"):
                raise ValueError("Unexpected archive path")

            if member.issym() or member.islnk():
                raise ValueError("Links are not allowed")

            if not (member.isdir() or member.isfile()):
                raise ValueError("Unsupported archive member type")

except (tarfile.TarError, OSError, ValueError) as error:
    print(f"[ERROR] Unsafe archive: {error}", file=sys.stderr)
    sys.exit(1)
PY

    if [ $? -ne 0 ]; then
        return 1
    fi

    mkdir -p "$RESTORE_DIR"

    local DESTINATION
    DESTINATION=$(mktemp -d "$RESTORE_DIR/restore_XXXXXX") || return 1

    if tar --no-same-owner --no-same-permissions \
        -xzf "$ARCHIVE" -C "$DESTINATION"; then
        echo "[OK] Backup restored successfully."
        echo "Restore location: $DESTINATION"
        tree "$DESTINATION"
    else
        echo "[ERROR] Restore failed."
        rm -rf "$DESTINATION"
        return 1
    fi
}

# Select the requested operation
case "${1:-backup}" in

    backup)
        create_backup
        ;;

    list)
        list_backups
        ;;

    restore)
        restore_backup "${2:-}"
        ;;

    *)
        echo "[ERROR] Invalid operation."
        echo "Usage: $0 {backup|list|restore <archive>}"
        exit 1
        ;;

esac
