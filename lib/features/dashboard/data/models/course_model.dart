import 'package:isar/isar.dart';
import 'semester_model.dart'; // We will create this next

// This line tells the generator to look here.
// It will show an error until we run the generator. Don't panic.
part 'course_model.g.dart';

@collection
class CourseModel {
  Id id = Isar.autoIncrement; // Auto-generate ID: 1, 2, 3...

  late String code; // e.g. "CSC 401"
  late int creditUnit; // e.g. 3
  late double score; // e.g. 65.0 (The user's grade)

  // This is a "Foreign Key" in SQL terms.
  // It links this course to a specific Semester.
  final semester = IsarLink<SemesterModel>();
}
