import java.util.Scanner;
import java.util.Locale;

public class Main {

    private static final double PASS_GRADE = 50.0;
    private static final Scanner scanner = new Scanner(System.in);

    // Read input and handle unexpected EOF
    private static String readLine() {
        if (!scanner.hasNextLine()) {
            System.err.println("\n[ERROR] Input closed.");
            System.exit(1);
        }

        return scanner.nextLine().strip();
    }

    // Read and validate the student name
    private static String readName() {
        while (true) {
            System.out.print("Enter student name: ");

            String name = readLine();

            if (name.isEmpty()) {
                System.out.println(
                    "[ERROR] Name cannot be empty."
                );
                continue;
            }

            return name;
        }
    }

    // Read and validate a grade
    private static double readGrade(String subject) {
        while (true) {
            System.out.print("Enter " + subject + " grade: ");

            String input = readLine();

            try {
                double grade = Double.parseDouble(input);

                // Reject NaN and infinity
                if (!Double.isFinite(grade)) {
                    System.out.println(
                        "[ERROR] Please enter a valid number."
                    );
                    continue;
                }

                // Validate grade range
                if (grade < 0 || grade > 100) {
                    System.out.println(
                        "[ERROR] Grade must be between 0 and 100."
                    );
                    continue;
                }

                return grade;

            } catch (NumberFormatException e) {
                System.out.println(
                    "[ERROR] Please enter a valid number."
                );
            }
        }
    }

    // Calculate the average
    private static double calculateAverage(
        double g1, double g2, double g3
    ) {
        return (g1 + g2 + g3) / 3.0;
    }

    // Determine the student result
    private static String getResult(double average) {
        return average >= PASS_GRADE ? "PASS" : "FAIL";
    }

    // Main program
    public static void main(String[] args) {

        System.out.println("");
        System.out.println("Student Grade Calculator - Java");
        System.out.println("");

        String name = readName();

        double grade1 = readGrade("first");
        double grade2 = readGrade("second");
        double grade3 = readGrade("third");

        double average = calculateAverage(
            grade1, grade2, grade3
        );

        System.out.println("");
        System.out.println("Student: " + name);

        System.out.printf(
            Locale.ROOT, "Average: %.2f%n", average
        );

        System.out.println("Result: " + getResult(average));
        System.out.println("");

        scanner.close();
    }
}
