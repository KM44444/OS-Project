#!/bin/bash

# Stop on unexpected command failure
set -e

# Define the project directory dynamically
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Define a safe test directory
TEST_DIR="$PROJECT_DIR/data/permissions_test"

# Create test directories
mkdir -p "$TEST_DIR/demo_directory"

# Define the test file
TEST_FILE="$TEST_DIR/test.txt"

# Create the test file
touch "$TEST_FILE"

echo "Permissions and User Management"

# Demonstrate numeric permissions
echo "Permission 644:"
chmod 644 "$TEST_FILE"
ls -l "$TEST_FILE"

echo "Permission 600:"
chmod 600 "$TEST_FILE"
ls -l "$TEST_FILE"

# Demonstrate symbolic permissions
echo "Adding execute permission to owner:"
chmod u+x "$TEST_FILE"
ls -l "$TEST_FILE"

# Demonstrate directory permissions
echo "Directory permission 755:"
chmod 755 "$TEST_DIR/demo_directory"
ls -ld "$TEST_DIR/demo_directory"

echo "Directory permission 700:"
chmod 700 "$TEST_DIR/demo_directory"
ls -ld "$TEST_DIR/demo_directory"

# Display permissions in numeric format
echo "Final file permissions:"
stat -c "%a %A %n" "$TEST_FILE"

echo "Final directory permissions:"
stat -c "%a %A %n" "$TEST_DIR/demo_directory"
# Display current user information
echo "User and Group Information"

echo "Current username:"
whoami

echo "User ID and Group ID:"
id

echo "User groups:"
groups

# Display current account information
echo "Account information:"
getent passwd "$(whoami)"

# Display primary group information
echo "Primary group information:"
getent group "$(id -gn)"
# Test current user permissions
echo "Permission Tests"

FAILED_TESTS=0

if [ -r "$TEST_FILE" ]; then
    echo "[PASS] File is readable."
else
    echo "[FAIL] File is not readable."
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

if [ -w "$TEST_FILE" ]; then
    echo "[PASS] File is writable."
else
    echo "[FAIL] File is not writable.
    FAILED_TESTS=$((FAILED_TESTS + 1))"
fi

if [ -x "$TEST_FILE" ]; then
    echo "[PASS] File has execute permission."
else
    echo "[FAIL] File has no execute permission."
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

# Remove execute permission
chmod u-x "$TEST_FILE"

# Verify that execute permission was removed
if [ ! -x "$TEST_FILE" ]; then
    echo "[PASS] Execute permission removed."
else
    echo "[FAIL] Execute permission was not removed."
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

echo "Final file permissions:"
stat -c "%a %A %n" "$TEST_FILE"
# Display user administration command examples
echo "User Administration Commands"

echo "Create a user: sudo useradd -m demo_user"
echo "Create a group: sudo groupadd demo_group"
echo "Add user to group: sudo usermod -aG demo_group demo_user"
echo "Delete a user: sudo userdel demo_user"
echo "Delete a group: sudo groupdel demo_group"

echo "[INFO] Administrative commands are displayed only."
echo "[INFO] No system accounts were modified."

echo "Permissions demonstration completed."

# Display the final test result
echo "Failed tests: $FAILED_TESTS"

if [ "$FAILED_TESTS" -gt 0 ]; then
    echo "[ERROR] Some permission tests failed."
    exit 1
else
    echo "[OK] All permission tests passed."
    exit 0
fi

