#!/bin/bash

# Stop on unexpected command failure
set -e
set -o pipefail

# Define the project directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Define the report directory
REPORT_DIR="$PROJECT_DIR/reports"

# Create the report directory if needed
mkdir -p "$REPORT_DIR"

# Define the report file
REPORT_FILE="$REPORT_DIR/system_report.txt"
{
echo "System Information Report"

echo "Current user:"
whoami

echo "Date and time:"
date

echo "Hostname:"
hostname

echo "Current directory:"
pwd

echo "Kernel version:"
uname -r

echo "Available processors:"
nproc

echo "System uptime:"
uptime

echo "Disk usage:"
df -h

echo "Memory usage:"
free -h

echo "Running processes:"
ps -eo pid,user,comm,%cpu,%mem
} | tee "$REPORT_FILE"

echo "[OK] System report saved."
echo "Report location: $REPORT_FILE"
