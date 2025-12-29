import 'package:isar/isar.dart';
import 'course_model.dart';

part 'semester_model.g.dart';

@collection
class SemesterModel {
  Id id = Isar.autoIncrement;

  late String name; // e.g. "Year 4 - Semester 1"
  late DateTime createdAt; // Useful for sorting lists by date

  // This is a "One-to-Many" relationship.
  // One Semester has MANY Courses.
  @Backlink(to: 'semester')
  final courses = IsarLinks<CourseModel>();
}
