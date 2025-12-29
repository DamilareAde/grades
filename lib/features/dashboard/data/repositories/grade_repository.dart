import 'package:isar/isar.dart';
import '../../../../main.dart'; // To access isarInstance
import '../models/course_model.dart';
import '../models/semester_model.dart';

class GradeRepository {
  // 1. Get all semesters (Sorted by date)
  Future<List<SemesterModel>> getSemesters() async {
    return await isarInstance.semesterModels
        .where()
        .sortByCreatedAtDesc() // Newest first
        .findAll();
  }

  // 2. Create a new Semester
  Future<void> addSemester(String name) async {
    final newSemester = SemesterModel()
      ..name = name
      ..createdAt = DateTime.now();

    await isarInstance.writeTxn(() async {
      await isarInstance.semesterModels.put(newSemester);
    });
  }

  // 3. Add a Course to a Semester
  Future<void> addCourse(
      int semesterId, String code, int unit, double score) async {
    final semester = await isarInstance.semesterModels.get(semesterId);

    if (semester != null) {
      final newCourse = CourseModel()
        ..code = code
        ..creditUnit = unit
        ..score = score
        ..semester.value = semester;

      await isarInstance.writeTxn(() async {
        await isarInstance.courseModels.put(newCourse);
        await newCourse.semester.save();
      });
    }
  }

  // 4. Delete a Semester
  Future<void> deleteSemester(int semesterId) async {
    await isarInstance.writeTxn(() async {
      await isarInstance.semesterModels.delete(semesterId);
    });
  }

  // 5. Watch courses for a specific semester (Live updates!)
  Stream<List<CourseModel>> watchCourses(int semesterId) async* {
    Query<CourseModel> query = isarInstance.courseModels
        .filter()
        .semester((q) => q.idEqualTo(semesterId))
        .build();

    yield await query.findAll();

    await for (final _ in query.watchLazy()) {
      yield await query.findAll();
    }
  }

  // 6. Update an existing Course (THIS WAS MISSING)
  Future<void> updateCourse(
      int courseId, String newCode, int newUnit, double newScore) async {
    final course = await isarInstance.courseModels.get(courseId);

    if (course != null) {
      await isarInstance.writeTxn(() async {
        course.code = newCode;
        course.creditUnit = newUnit;
        course.score = newScore;
        await isarInstance.courseModels.put(course);
      });
    }
  }

  // 7. Delete a Course (THIS WAS MISSING)
  Future<void> deleteCourse(int courseId) async {
    await isarInstance.writeTxn(() async {
      await isarInstance.courseModels.delete(courseId);
    });
  }
}
