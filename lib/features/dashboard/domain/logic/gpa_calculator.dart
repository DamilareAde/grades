import '../../data/models/course_model.dart';

class GpaCalculator {
  // 1. Convert Score (0-100) to Points (0-5)
  // Caleb / NUC Standard 5.0 Scale
  static int getPoint(double score) {
    if (score >= 70) return 5; // A
    if (score >= 60) return 4; // B
    if (score >= 50) return 3; // C
    if (score >= 45) return 2; // D
    if (score >= 40) return 1; // E
    return 0; // F
  }

  // 2. Convert Score to Letter Grade (For display)
  static String getGrade(double score) {
    if (score >= 70) return 'A';
    if (score >= 60) return 'B';
    if (score >= 50) return 'C';
    if (score >= 45) return 'D';
    if (score >= 40) return 'E';
    return 'F';
  }

  // 3. The Main Algorithm
  static double calculate(List<CourseModel> courses) {
    if (courses.isEmpty) return 0.0;

    double totalQualityPoints = 0; // (Unit * Point)
    int totalCreditUnits = 0; // (Sum of Units)

    for (var course in courses) {
      int point = getPoint(course.score);

      totalQualityPoints += (course.creditUnit * point);
      totalCreditUnits += course.creditUnit;
    }

    if (totalCreditUnits == 0) return 0.0;

    // Return to 2 decimal places (e.g. 3.45)
    return double.parse(
        (totalQualityPoints / totalCreditUnits).toStringAsFixed(2));
  }

  // 4. Calculate Required GPA to hit a Target
  // Returns -1 if it's impossible (e.g. requires > 5.0)
  static double calculateRequiredGpa({
    required double currentCgpa,
    required int currentUnits,
    required double targetCgpa,
    required int remainingUnits,
  }) {
    // Formula:
    // (CurrentPoints + FuturePoints) / (CurrentUnits + FutureUnits) = TargetCGPA
    // FuturePoints = (Target * TotalUnits) - CurrentPoints

    double currentPoints = currentCgpa * currentUnits;
    int totalUnits = currentUnits + remainingUnits;

    double requiredTotalPoints = targetCgpa * totalUnits;
    double pointsNeeded = requiredTotalPoints - currentPoints;

    double requiredGpa = pointsNeeded / remainingUnits;

    return requiredGpa;
  }
}
