#!/bin/bash

# Stop the script if a command fails
set -e

# Define the main test directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_DIR="$PROJECT_DIR/data/file_management"

# Display the title
echo "File and Directory Management"

# Create the main directory and subdirectories
mkdir -p "$BASE_DIR"/{documents,images,temp}

# Navigate to the test directory
cd "$BASE_DIR" || exit 1

# Remove designated temporary test files
rm -f -- images/sample.jpg
rm -f -- temp/sample.jpg
rm -f -- temp/renamed_sample.jpg

# Create sample files
touch documents/student.txt
touch images/sample.jpg
touch temp/test.txt

echo "[OK] Sample files created."

# Copy a file only if the destination does not exist
if [ ! -e documents/student_copy.txt ]; then
    cp documents/student.txt documents/student_copy.txt
    echo "[OK] File copied."
else
    echo "[SKIP] Copy already exists."
fi

# Move a sample file
mv images/sample.jpg temp/sample.jpg
echo "[OK] File moved."

# Rename the sample file
mv temp/sample.jpg temp/renamed_sample.jpg
echo "[OK] File renamed."

# Delete a designated temporary file
rm -f -- temp/test.txt
echo "[OK] Temporary file deleted."

# Display absolute and relative paths
echo "Absolute path: $BASE_DIR/documents/student.txt"
echo "Relative path: documents/student.txt"

# Display the final directory structure
tree "$BASE_DIR"

echo "All operations completed successfully."

