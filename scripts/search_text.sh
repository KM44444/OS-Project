#!/bin/bash

# Stop the script if an unexpected command fails
set -e
set -o pipefail

# Define project and data directories
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATA_DIR="$PROJECT_DIR/data/search_test"
REPORT_DIR="$PROJECT_DIR/reports"

# Check if the data directory exists
if [ ! -d "$DATA_DIR" ]; then
    echo "[ERROR] Data directory not found."
    exit 1
fi

# Create the reports directory
mkdir -p "$REPORT_DIR"

# Define the students file
STUDENTS_FILE="$DATA_DIR/students.txt"

# Check if the students file exists
if [ ! -f "$STUDENTS_FILE" ]; then
    echo "[ERROR] Students file not found."
    exit 1
fi

# Display the title
echo "Search and Text Processing"

# Search for text files
echo "Text files:"
find "$DATA_DIR" -type f -name "*.txt"

# Display the first three lines
echo "First 3 lines:"
head -n 3 "$STUDENTS_FILE"

# Display the last three lines
echo "Last 3 lines:"
tail -n 3 "$STUDENTS_FILE"

# Sort and remove duplicate lines
echo "Sorted unique records:"
sort "$STUDENTS_FILE" | uniq

# Count the total number of lines
echo "Total records:"
wc -l < "$STUDENTS_FILE"
# Ask the user for a search keyword
read -r -p "Enter a search keyword: " KEYWORD

# Validate the user input
if [ -z "$KEYWORD" ]; then
    echo "[ERROR] Keyword cannot be empty."
    exit 1
fi

# Search for matching records
echo "Matching records:"

if grep -iF -- "$KEYWORD" "$STUDENTS_FILE"; then
    echo "[OK] Matching records found."
else
    STATUS=$?

    if [ "$STATUS" -eq 1 ]; then
        echo "[INFO] No matching records found."
    else
        echo "[ERROR] Search failed."
        exit "$STATUS"
    fi
fi
# Count matching records
MATCH_COUNT=$(grep -iF -c -- "$KEYWORD" "$STUDENTS_FILE") || {
    STATUS=$?

    if [ "$STATUS" -ne 1 ]; then
        exit "$STATUS"
    fi
}

# Count text files
FILE_COUNT=$(find "$DATA_DIR" -type f -name "*.txt" | wc -l)

# Define the report file
REPORT_FILE="$REPORT_DIR/search_report.txt"

# Save search information to the report
{
    echo "Search and Text Processing Report"
    echo "Date: $(date)"
    echo "Keyword: $KEYWORD"
    echo "Text files: $FILE_COUNT"
    echo "Total records: $(wc -l < "$STUDENTS_FILE")"
    echo "Matching records: $MATCH_COUNT"
    echo "------------------------------"
    echo "Search results:"

    if [ "$MATCH_COUNT" -gt 0 ]; then
        grep -iF -- "$KEYWORD" "$STUDENTS_FILE"
    else
        echo "No matching records found."
    fi
} > "$REPORT_FILE"

echo "Matching records count: $MATCH_COUNT"
echo "[OK] Report saved to: $REPORT_FILE"
