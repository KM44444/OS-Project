import sys


# Read one line and handle an unexpectedly closed input stream.
def read_input(prompt):
    try:
        return input(prompt)
    except EOFError:
        print("\n[ERROR] Input closed.", file=sys.stderr)
        raise SystemExit(1)


# Read and validate a grade
def read_grade(subject):
    while True:
        try:
            grade = float(read_input(f"Enter {subject} grade: "))

            if 0 <= grade <= 100:
                return grade

            print("[ERROR] Grade must be between 0 and 100.")

        except ValueError:
            print("[ERROR] Please enter a valid number.")


# Display the program title
print("Student Grade Calculator - Python")

# Read and validate the student name
while True:
    name = read_input("Enter student name: ").strip()

    if name:
        break

    print("[ERROR] Name cannot be empty.")

# Read three grades
grade1 = read_grade("first")
grade2 = read_grade("second")
grade3 = read_grade("third")

# Calculate the average
average = (grade1 + grade2 + grade3) / 3

# Determine the result
if average >= 50:
    result = "PASS"
else:
    result = "FAIL"

# Display the final result
print("------------------------------")
print(f"Student: {name}")
print(f"Average: {average:.2f}")
print(f"Result: {result}")
