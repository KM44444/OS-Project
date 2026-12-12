#!/bin/bash

# Define the project directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Define the scripts directory
SCRIPTS_DIR="$PROJECT_DIR/scripts"

# Run a script and check its exit status
run_script() {

    local SCRIPT_NAME="$1"
    shift

    local SCRIPT_PATH="$SCRIPTS_DIR/$SCRIPT_NAME"

    # Check if the script exists
    if [ ! -f "$SCRIPT_PATH" ]; then
        echo "[ERROR] Script not found: $SCRIPT_NAME"
        return 1
    fi

    # Execute the selected script
    if bash "$SCRIPT_PATH" "$@"; then
        echo "[OK] Operation completed successfully."
    else
        local STATUS=$?
        echo "[ERROR] Operation failed. Exit status: $STATUS"
        return "$STATUS"
    fi
}

# Display the main menu
show_menu() {
    echo "    LINUX ADMINISTRATION TOOLKIT"
    echo "1. File and Directory Management"
    echo "2. Search and Text Processing"
    echo "3. Permissions and User Management"
    echo "4. System Information Report"
    echo "5. Create Backup"
    echo "6. List Available Backups"
    echo "7. Restore Backup"
    echo "0. Exit"
}

# Main application loop
while true; do

    show_menu

    if ! read -r -p "Enter your choice: " CHOICE; then
        echo "Input closed. Exiting."
        exit 0
    fi

    case "$CHOICE" in

1)
    run_script file_management.sh
    ;;

2)
    run_script search_text.sh
    ;;

3)
    run_script permissions.sh
    ;;

4)
    run_script system_info.sh
    ;;

5)
    run_script backup.sh backup
    ;;

6)
    run_script backup.sh list
    ;;

7)
    run_script backup.sh list

    if read -r -p "Enter backup archive path: " ARCHIVE; then

        if [ -z "$ARCHIVE" ]; then
            echo "[ERROR] Archive path cannot be empty."
        else
            run_script backup.sh restore "$ARCHIVE"
        fi

    else
        echo "[ERROR] Unable to read archive path."
    fi
    ;;

        0)
            echo "Thank you for using the toolkit."
            exit 0
            ;;

        *)
            echo "[ERROR] Invalid choice. Please try again."
            ;;

    esac

    echo

done
