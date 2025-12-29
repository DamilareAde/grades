import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/course_model.dart';
import '../../data/models/semester_model.dart';
import '../../data/repositories/grade_repository.dart';
import '../../../../main.dart'; // to access isarInstance

// 1. The Repository Provider (Just gives us access to the repo functions)
final gradeRepositoryProvider = Provider((ref) => GradeRepository());

// 2. The Stream Provider (Watches the DB for changes)
// Whenever the database changes, this provider emits a new list!
final semestersStreamProvider =
    StreamProvider<List<SemesterModel>>((ref) async* {
  // Return the initial data immediately
  yield await ref.read(gradeRepositoryProvider).getSemesters();

  // Watch for changes!
  // This is the "Offline-First" magic.
  Stream<void> watcher = isarInstance.semesterModels.watchLazy();

  await for (final _ in watcher) {
    // When a change happens, fetch the new list
    yield await ref.read(gradeRepositoryProvider).getSemesters();
  }
});

// 3. The Courses Provider (Needs a Semester ID to work)
// Usage: ref.watch(coursesStreamProvider(semesterId))
final coursesStreamProvider =
    StreamProvider.family<List<CourseModel>, int>((ref, semesterId) {
  final repo = ref.read(gradeRepositoryProvider);
  return repo.watchCourses(semesterId);
});
