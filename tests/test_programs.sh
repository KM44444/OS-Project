#!/usr/bin/env bash
set -uo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
mkdir -p "$TMP_DIR/build"

pass() { PASS=$((PASS + 1)); printf '[PASS] %s\n' "$1"; }
fail() { FAIL=$((FAIL + 1)); printf '[FAIL] %s\n' "$1"; }

check_program() {
    local name="$1"
    local executable="$2"
    local command_type="$3"
    local source="$4"
    local compile_cmd="$5"

    if [ -n "$compile_cmd" ]; then
        if ! eval "$compile_cmd" >"$TMP_DIR/compile.log" 2>&1; then
            fail "$name compilation"
            sed -n '1,12p' "$TMP_DIR/compile.log"
            return
        fi
        pass "$name compilation"
    fi

    local input='Test Student
80
70
90
'
    if [ "$command_type" = "python" ]; then
        "$executable" "$source" <<<"$input" >"$TMP_DIR/$name.log" 2>&1
    elif [ "$command_type" = "bash" ]; then
        bash "$source" <<<"$input" >"$TMP_DIR/$name.log" 2>&1
    elif [ "$command_type" = "java" ]; then
        java -cp "$TMP_DIR/build/java" Main <<<"$input" >"$TMP_DIR/$name.log" 2>&1
    else
        "$executable" <<<"$input" >"$TMP_DIR/$name.log" 2>&1
    fi
    if [ "$?" -eq 0 ] && grep -q 'Average: 80.00' "$TMP_DIR/$name.log" && grep -q 'Result: PASS' "$TMP_DIR/$name.log"; then
        pass "$name valid grade calculation"
    else
        fail "$name valid grade calculation"
        sed -n '1,12p' "$TMP_DIR/$name.log"
    fi

    local fail_input='Test Student
10
20
30
'
    if [ "$command_type" = "python" ]; then
        "$executable" "$source" <<<"$fail_input" >"$TMP_DIR/${name}_fail.log" 2>&1
    elif [ "$command_type" = "bash" ]; then
        bash "$source" <<<"$fail_input" >"$TMP_DIR/${name}_fail.log" 2>&1
    elif [ "$command_type" = "java" ]; then
        java -cp "$TMP_DIR/build/java" Main <<<"$fail_input" >"$TMP_DIR/${name}_fail.log" 2>&1
    else
        "$executable" <<<"$fail_input" >"$TMP_DIR/${name}_fail.log" 2>&1
    fi
    if [ "$?" -eq 0 ] && grep -q 'Average: 20.00' "$TMP_DIR/${name}_fail.log" && grep -q 'Result: FAIL' "$TMP_DIR/${name}_fail.log"; then
        pass "$name failing grade calculation"
    else
        fail "$name failing grade calculation"
    fi

    local invalid_input='Test Student
not-a-number
101
80
70
90
'
    if [ "$command_type" = "python" ]; then
        "$executable" "$source" <<<"$invalid_input" >"$TMP_DIR/${name}_invalid.log" 2>&1
    elif [ "$command_type" = "bash" ]; then
        bash "$source" <<<"$invalid_input" >"$TMP_DIR/${name}_invalid.log" 2>&1
    elif [ "$command_type" = "java" ]; then
        java -cp "$TMP_DIR/build/java" Main <<<"$invalid_input" >"$TMP_DIR/${name}_invalid.log" 2>&1
    else
        "$executable" <<<"$invalid_input" >"$TMP_DIR/${name}_invalid.log" 2>&1
    fi
    if [ "$?" -eq 0 ] && grep -q 'Please enter a valid number' "$TMP_DIR/${name}_invalid.log" && grep -q 'Grade must be between 0 and 100' "$TMP_DIR/${name}_invalid.log" && grep -q 'Average: 80.00' "$TMP_DIR/${name}_invalid.log"; then
        pass "$name rejects invalid and out-of-range grades"
    else
        fail "$name rejects invalid and out-of-range grades"
    fi

    # Every implementation must terminate with a non-zero status on unexpected EOF.
    if [ "$command_type" = "python" ]; then
        "$executable" "$source" </dev/null >"$TMP_DIR/${name}_eof.log" 2>&1
    elif [ "$command_type" = "bash" ]; then
        bash "$source" </dev/null >"$TMP_DIR/${name}_eof.log" 2>&1
    elif [ "$command_type" = "java" ]; then
        java -cp "$TMP_DIR/build/java" Main </dev/null >"$TMP_DIR/${name}_eof.log" 2>&1
    else
        "$executable" </dev/null >"$TMP_DIR/${name}_eof.log" 2>&1
    fi
    local eof_status=$?
    if [ "$eof_status" -ne 0 ] && grep -q 'Input closed' "$TMP_DIR/${name}_eof.log"; then
        pass "$name handles closed input"
    else
        fail "$name handles closed input"
    fi
}

if command -v python3 >/dev/null 2>&1; then
    check_program "Python" "$(command -v python3)" python "$PROJECT_DIR/programs/python/main.py" ""
else
    fail "Python runtime available"
fi

if command -v gcc >/dev/null 2>&1; then
    if gcc -Wall -Wextra -std=c17 "$PROJECT_DIR/programs/c/main.c" -o "$TMP_DIR/build/grade_c"; then
        pass "C compilation"
        check_program "C" "$TMP_DIR/build/grade_c" executable "$PROJECT_DIR/programs/c/main.c" ""
    else
        fail "C compilation"
    fi
else
    fail "GCC compiler available"
fi

if command -v g++ >/dev/null 2>&1; then
    if g++ -Wall -Wextra -std=c++17 "$PROJECT_DIR/programs/cpp/main.cpp" -o "$TMP_DIR/build/grade_cpp"; then
        pass "C++ compilation"
        check_program "C++" "$TMP_DIR/build/grade_cpp" executable "$PROJECT_DIR/programs/cpp/main.cpp" ""
    else
        fail "C++ compilation"
    fi
else
    fail "G++ compiler available"
fi

if command -v javac >/dev/null 2>&1 && command -v java >/dev/null 2>&1; then
    if javac -d "$TMP_DIR/build/java" "$PROJECT_DIR/programs/java/Main.java"; then
        pass "Java compilation"
        check_program "Java" "$(command -v java)" java "$PROJECT_DIR/programs/java/Main.java" ""
    else
        fail "Java compilation"
    fi
else
    fail "Java compiler/runtime available"
fi

if command -v bash >/dev/null 2>&1 && command -v awk >/dev/null 2>&1; then
    check_program "Bash" "$(command -v bash)" bash "$PROJECT_DIR/programs/bash/main.sh" ""
else
    fail "Bash and AWK available"
fi

printf '\nProgram test summary: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
