#!/bin/bash

set -euo pipefail

export LC_ALL=C

readonly PASS_GRADE=50

# Read input and handle unexpected EOF
read_input() {
    local prompt="$1"
    local value

    if ! read -r -p "$prompt" value; then
        echo "[ERROR] Input closed." >&2
        exit 1
    fi

    printf '%s' "$value"
}

# Remove leading and trailing whitespace
trim() {
    local text="$1"

    text="${text#"${text%%[![:space:]]*}"}"
    text="${text%"${text##*[![:space:]]}"}"

    printf '%s' "$text"
}

# Read and validate student name
read_name() {
    local name

    while true; do
        name=$(read_input "Enter student name: ") || exit 1
        name=$(trim "$name")

        if [[ -n "$name" ]]; then
            printf '%s' "$name"
            return 0
        fi

        echo "[ERROR] Name cannot be empty." >&2
    done
}

# Read and validate a grade
read_grade() {
    local subject="$1"
    local grade

    while true; do

        grade=$(read_input "Enter $subject grade: ") || exit 1
        grade=$(trim "$grade")

        # Validate numeric format
        if [[ ! "$grade" =~ ^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$ ]]; then
            echo "[ERROR] Please enter a valid number." >&2
            continue
        fi

        # Validate grade range
        if ! awk -v g="$grade" 'BEGIN {
            exit !(g >= 0 && g <= 100)
        }'; then

            echo "[ERROR] Grade must be between 0 and 100." >&2
            continue
        fi

        printf '%s' "$grade"
        return 0
    done
}

# Calculate the average
calculate_average() {
    awk -v g1="$1" -v g2="$2" -v g3="$3" 'BEGIN {
        printf "%.17g", (g1 + g2 + g3) / 3
    }'
}

# Determine the student result
get_result() {
    awk -v avg="$1" -v pass="$PASS_GRADE" 'BEGIN {
        if (avg >= pass)
            print "PASS"
        else
            print "FAIL"
    }'
}

# Main program
main() {

    echo ""
    echo "Student Grade Calculator - Bash"
    echo ""

    local name grade1 grade2 grade3 average result

    name=$(read_name) || exit 1

    grade1=$(read_grade "first") || exit 1
    grade2=$(read_grade "second") || exit 1
    grade3=$(read_grade "third") || exit 1

    average=$(calculate_average "$grade1" "$grade2" "$grade3")
    result=$(get_result "$average")

    echo ""
    echo "Student: $name"
    printf "Average: %.2f\n" "$average"
    echo "Result: $result"
    echo ""
}

main "$@"
