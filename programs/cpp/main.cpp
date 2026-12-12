#include <iostream>
#include <iomanip>
#include <string>
#include <sstream>
#include <cmath>
#include <cstdlib>

using namespace std;

constexpr double PASS_GRADE = 50.0;

// Read a complete line and handle closed input
string read_line() {
    string input;

    if (!getline(cin, input)) {
        cerr << "\n[ERROR] Input closed.\n";
        exit(EXIT_FAILURE);
    }

    return input;
}

// Remove leading and trailing whitespace
string trim(const string& text) {
    size_t first = text.find_first_not_of(" \t\r\n\f\v");

    if (first == string::npos) {
        return "";
    }

    size_t last = text.find_last_not_of(" \t\r\n\f\v");

    return text.substr(first, last - first + 1);
}

// Read and validate the student name
string read_name() {
    while (true) {
        cout << "Enter student name: ";

        string name = trim(read_line());

        if (name.empty()) {
            cout << "[ERROR] Name cannot be empty.\n";
            continue;
        }

        return name;
    }
}

// Read and validate a grade
double read_grade(const string& subject) {
    while (true) {
        cout << "Enter " << subject << " grade: ";

        string input = trim(read_line());
        istringstream stream(input);

        double grade;
        char extra;

        // Reject invalid numeric input
        if (!(stream >> grade) ||
            (stream >> extra) ||
            !isfinite(grade)) {

            cout << "[ERROR] Please enter a valid number.\n";
            continue;
        }

        // Validate the grade range
        if (grade < 0 || grade > 100) {
            cout << "[ERROR] Grade must be between 0 and 100.\n";
            continue;
        }

        return grade;
    }
}

// Calculate the average
double calculate_average(double g1, double g2, double g3) {
    return (g1 + g2 + g3) / 3.0;
}

// Determine the student result
string get_result(double average) {
    return average >= PASS_GRADE ? "PASS" : "FAIL";
}

// Main program
int main() {
    cout << "\n";
    cout << "Student Grade Calculator - C++\n";
    cout << "\n";

    string name = read_name();

    double grade1 = read_grade("first");
    double grade2 = read_grade("second");
    double grade3 = read_grade("third");

    double average = calculate_average(
        grade1, grade2, grade3
    );

    cout << "\n";
    cout << "Student: " << name << '\n';
    cout << fixed << setprecision(2);
    cout << "Average: " << average << '\n';
    cout << "Result: " << get_result(average) << '\n';
    cout << "\n";

    return EXIT_SUCCESS;
}
