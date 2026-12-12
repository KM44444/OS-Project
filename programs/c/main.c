#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
#include <errno.h>

#define BUFFER_SIZE 256
#define PASS_GRADE 50.0

// Read a complete line safely
int read_line(char *buffer, int size) {
    if (fgets(buffer, size, stdin) == NULL) {
        fprintf(stderr, "\n[ERROR] Input closed.\n");
        exit(EXIT_FAILURE);
    }

    if (strchr(buffer, '\n') == NULL && !feof(stdin)) {
        int ch;

        while ((ch = getchar()) != '\n' && ch != EOF) {
        }

        printf("[ERROR] Input is too long.\n");
        return 0;
    }

    buffer[strcspn(buffer, "\r\n")] = '\0';

    return 1;
}

// Remove leading and trailing whitespace
void trim(char *text) {
    char *start = text;

    while (isspace((unsigned char)*start)) {
        start++;
    }

    memmove(text, start, strlen(start) + 1);

    size_t length = strlen(text);

    while (length > 0 &&
           isspace((unsigned char)text[length - 1])) {
        text[--length] = '\0';
    }
}

// Read and validate the student name
void read_name(char *name, int size) {
    while (1) {
        printf("Enter student name: ");
        fflush(stdout);

        if (!read_line(name, size)) {
            continue;
        }

        trim(name);

        if (strlen(name) == 0) {
            printf("[ERROR] Name cannot be empty.\n");
            continue;
        }

        return;
    }
}

// Read and validate a numeric grade
double read_grade(const char *subject) {
    char buffer[BUFFER_SIZE];
    char *end;
    double grade;

    while (1) {
        printf("Enter %s grade: ", subject);
        fflush(stdout);

        if (!read_line(buffer, BUFFER_SIZE)) {
            continue;
        }

        trim(buffer);

        errno = 0;
        grade = strtod(buffer, &end);

        // Reject invalid numeric input
        if (end == buffer || *end != '\0' ||
            errno == ERANGE || !isfinite(grade)) {
            printf("[ERROR] Please enter a valid number.\n");
            continue;
        }

        // Validate the grade range
        if (grade < 0 || grade > 100) {
            printf("[ERROR] Grade must be between 0 and 100.\n");
            continue;
        }

        return grade;
    }
}

// Calculate the average of three grades
double calculate_average(double g1, double g2, double g3) {
    return (g1 + g2 + g3) / 3.0;
}

// Determine the student's result
const char *get_result(double average) {
    return average >= PASS_GRADE ? "PASS" : "FAIL";
}

// Main program
int main(void) {
    char name[BUFFER_SIZE];

    printf("\n");
    printf("Student Grade Calculator - C\n");
    printf("\n");

    read_name(name, BUFFER_SIZE);

    double grade1 = read_grade("first");
    double grade2 = read_grade("second");
    double grade3 = read_grade("third");

    double average = calculate_average(
        grade1, grade2, grade3
    );

    printf("\n");
    printf("Student: %s\n", name);
    printf("Average: %.2f\n", average);
    printf("Result: %s\n", get_result(average));
    printf("\n");

    return EXIT_SUCCESS;
}
