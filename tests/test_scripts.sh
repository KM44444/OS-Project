#!/usr/bin/env bash
set -uo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

pass() { PASS=$((PASS + 1)); printf '[PASS] %s\n' "$1"; }
fail() { FAIL=$((FAIL + 1)); printf '[FAIL] %s\n' "$1"; }

run_case() {
    local description="$1"; shift
    if "$@" >"$TMP_DIR/output.log" 2>&1; then
        pass "$description"
    else
        local status=$?
        fail "$description (exit: $status)"
        sed -n '1,12p' "$TMP_DIR/output.log"
    fi
}

# Run project scripts in an isolated copy so tests do not alter user data.
mkdir -p "$TMP_DIR/project"
cp -a "$PROJECT_DIR/scripts" "$PROJECT_DIR/data" "$TMP_DIR/project/"
mkdir -p "$TMP_DIR/project/reports" "$TMP_DIR/project/backups"

# The project documents tree as a dependency. This display-only shim keeps
# functional tests runnable in minimal CI containers where tree is absent.
if ! command -v tree >/dev/null 2>&1; then
    mkdir -p "$TMP_DIR/test-bin"
    cat >"$TMP_DIR/test-bin/tree" <<'TREE'
#!/usr/bin/env bash
find "${1:-.}" -print
TREE
    chmod +x "$TMP_DIR/test-bin/tree"
    export PATH="$TMP_DIR/test-bin:$PATH"
fi

for script in "$TMP_DIR/project"/scripts/*.sh; do
    run_case "Bash syntax: $(basename "$script")" bash -n "$script"
done

run_case "File management operations" bash "$TMP_DIR/project/scripts/file_management.sh"

printf 'Linux\n' | bash "$TMP_DIR/project/scripts/search_text.sh" >"$TMP_DIR/search.log" 2>&1
status=$?
if [ "$status" -eq 0 ] && grep -q 'Matching records count: 4' "$TMP_DIR/search.log"; then
    pass "Search script finds expected matching records"
else
    fail "Search script finds expected matching records"
fi

if printf '\n' | bash "$TMP_DIR/project/scripts/search_text.sh" >"$TMP_DIR/empty.log" 2>&1; then
    fail "Search script rejects an empty keyword"
else
    pass "Search script rejects an empty keyword"
fi

run_case "Permissions and user information" bash "$TMP_DIR/project/scripts/permissions.sh"
run_case "System information report" bash "$TMP_DIR/project/scripts/system_info.sh"

if bash "$TMP_DIR/project/scripts/backup.sh" backup >"$TMP_DIR/backup.log" 2>&1; then
    ARCHIVE="$(find "$TMP_DIR/project/backups" -type f -name '*.tar.gz' -print -quit)"
    if [ -n "$ARCHIVE" ] && tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
        pass "Backup creation and archive integrity"
    else
        fail "Backup creation and archive integrity"
    fi

    if bash "$TMP_DIR/project/scripts/backup.sh" list | grep -q '\.tar\.gz'; then
        pass "Backup listing"
    else
        fail "Backup listing"
    fi

    if bash "$TMP_DIR/project/scripts/backup.sh" restore "$ARCHIVE" >"$TMP_DIR/restore.log" 2>&1; then
        RESTORED="$(find "$TMP_DIR/project/data/restore_test" -type f -name project.txt -print -quit)"
        if [ -n "$RESTORED" ] && grep -q 'Operating Systems Project' "$RESTORED"; then
            pass "Backup restoration content verification"
        else
            fail "Backup restoration content verification"
        fi
    else
        fail "Backup restoration command"
    fi
else
    fail "Backup creation command"
fi

printf 'not a gzip archive\n' >"$TMP_DIR/corrupt.tar.gz"
if bash "$TMP_DIR/project/scripts/backup.sh" restore "$TMP_DIR/corrupt.tar.gz" >"$TMP_DIR/corrupt.log" 2>&1; then
    fail "Corrupted backup archive is rejected"
else
    pass "Corrupted backup archive is rejected"
fi

python3 - "$TMP_DIR/traversal.tar.gz" <<'PY'
import io
import sys
import tarfile
with tarfile.open(sys.argv[1], "w:gz") as archive:
    payload = b"must not be extracted"
    member = tarfile.TarInfo("backup_test/../../outside.txt")
    member.size = len(payload)
    archive.addfile(member, io.BytesIO(payload))
PY
if bash "$TMP_DIR/project/scripts/backup.sh" restore "$TMP_DIR/traversal.tar.gz" >"$TMP_DIR/traversal.log" 2>&1; then
    fail "Backup restoration rejects parent-directory traversal"
else
    pass "Backup restoration rejects parent-directory traversal"
fi


# Generate malicious archives for security regression tests.
python3 - "$TMP_DIR" <<'PY'
import io
import os
import sys
import tarfile

tmp = sys.argv[1]

def add_file(tar, name):
    data = b"malicious test payload"
    member = tarfile.TarInfo(name)
    member.size = len(data)
    tar.addfile(member, io.BytesIO(data))

# Absolute path
with tarfile.open(os.path.join(tmp, "absolute.tar.gz"), "w:gz") as tar:
    add_file(tar, "/tmp/outside.txt")

# Unexpected top-level entry
with tarfile.open(os.path.join(tmp, "unexpected.tar.gz"), "w:gz") as tar:
    add_file(tar, "unexpected/outside.txt")

# Malicious symbolic link
with tarfile.open(os.path.join(tmp, "symlink.tar.gz"), "w:gz") as tar:
    link = tarfile.TarInfo("backup_test/malicious_link")
    link.type = tarfile.SYMTYPE
    link.linkname = "../../outside.txt"
    tar.addfile(link)

# Malicious hard link
with tarfile.open(os.path.join(tmp, "hardlink.tar.gz"), "w:gz") as tar:
    link = tarfile.TarInfo("backup_test/malicious_link")
    link.type = tarfile.LNKTYPE
    link.linkname = "../../outside.txt"
    tar.addfile(link)
PY

# Verify every malicious archive is rejected for the expected reason.
for test_name in absolute unexpected symlink hardlink; do
    archive="$TMP_DIR/$test_name.tar.gz"

    if bash "$TMP_DIR/project/scripts/backup.sh" restore "$archive" \
        >"$TMP_DIR/$test_name.log" 2>&1; then
        fail "Backup rejects $test_name archive"
    elif grep -q '\[ERROR\] Unsafe archive:' "$TMP_DIR/$test_name.log"; then
        pass "Backup rejects $test_name archive"
    else
        fail "Backup rejects $test_name archive for the expected reason"
    fi
done


printf '0\n' | bash "$TMP_DIR/project/scripts/main_menu.sh" >"$TMP_DIR/menu.log" 2>&1
status=$?
if [ "$status" -eq 0 ] && grep -q 'Thank you for using the toolkit' "$TMP_DIR/menu.log"; then
    pass "Main menu exits normally"
else
    fail "Main menu exits normally"
fi

if bash "$TMP_DIR/project/scripts/main_menu.sh" </dev/null >"$TMP_DIR/eof.log" 2>&1; then
    if grep -q 'Input closed. Exiting.' "$TMP_DIR/eof.log"; then
        pass "Main menu handles closed standard input"
    else
        fail "Main menu handles closed standard input"
    fi
else
    fail "Main menu handles closed standard input"
fi

printf '\nScript test summary: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
