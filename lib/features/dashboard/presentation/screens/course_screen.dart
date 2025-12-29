import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/semester_model.dart';
import '../../data/models/course_model.dart';
import '../../domain/logic/gpa_calculator.dart';
import '../providers/grade_providers.dart';

class CourseScreen extends ConsumerWidget {
  final SemesterModel semester;

  const CourseScreen({super.key, required this.semester});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider(semester.id));

    return Scaffold(
      backgroundColor: Colors.grey.shade100, // Matches Home Screen
      appBar: AppBar(
        title: Text(semester.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        titleTextStyle: const TextStyle(
            color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
      ),

      body: coursesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
        data: (courses) {
          // Calculate Logic
          final gpa = GpaCalculator.calculate(courses);
          final totalUnits =
              courses.fold(0, (sum, item) => sum + item.creditUnit);

          return Column(
            children: [
              // 1. TOP SUMMARY CARD (The "Dashboard" look)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade800, Colors.blue.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Total Units Column
                    Column(
                      children: [
                        const Text("Total Units",
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          "$totalUnits",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    // Divider
                    Container(height: 40, width: 1, color: Colors.white24),
                    // GPA Column
                    Column(
                      children: [
                        const Text("Semester GPA",
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          gpa.toStringAsFixed(2),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. THE COURSE LIST
              Expanded(
                child: courses.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: courses.length,
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return _buildCourseTile(context, ref, course);
                        },
                      ),
              ),
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCourseDialog(context, ref),
        backgroundColor: Colors.blue.shade800,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildCourseTile(
      BuildContext context, WidgetRef ref, CourseModel course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // Left: Course Code & Units
        title: Text(course.code,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              Icon(Icons.confirmation_number_outlined,
                  size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text("${course.creditUnit} Units",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              const SizedBox(width: 12),
              Icon(Icons.bar_chart, size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text("${course.score.toInt()} Score",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ],
          ),
        ),
        // Right: The Grade Badge
        trailing: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getColor(course.score).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
                color: _getColor(course.score).withOpacity(0.5), width: 2),
          ),
          child: Center(
            child: Text(
              GpaCalculator.getGrade(course.score),
              style: TextStyle(
                  color: _getColor(course.score),
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
        ),
        onTap: () => _showEditDialog(context, ref, course),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No courses added yet",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Color _getColor(double score) {
    if (score >= 70) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 50) return Colors.orange;
    if (score >= 45) return Colors.deepOrange;
    return Colors.red;
  }

  // --- DIALOGS (Same Logic, just copied here for completeness) ---

  void _showAddCourseDialog(BuildContext context, WidgetRef ref) {
    final codeController = TextEditingController();
    final unitController = TextEditingController();
    final scoreController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Course"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: codeController,
                decoration:
                    const InputDecoration(labelText: "Code (e.g. CSC 401)"),
                autofocus: true),
            const SizedBox(height: 10),
            TextField(
                controller: unitController,
                decoration: const InputDecoration(labelText: "Units"),
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TextField(
                controller: scoreController,
                decoration: const InputDecoration(labelText: "Score (0-100)"),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final unit = int.tryParse(unitController.text) ?? 0;
              final score = double.tryParse(scoreController.text) ?? 0.0;
              if (codeController.text.isNotEmpty && unit > 0) {
                ref
                    .read(gradeRepositoryProvider)
                    .addCourse(semester.id, codeController.text, unit, score);
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
      BuildContext context, WidgetRef ref, CourseModel course) {
    final codeController = TextEditingController(text: course.code);
    final unitController =
        TextEditingController(text: course.creditUnit.toString());
    final scoreController =
        TextEditingController(text: course.score.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Course"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: "Code")),
            const SizedBox(height: 10),
            TextField(
                controller: unitController,
                decoration: const InputDecoration(labelText: "Units"),
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TextField(
                controller: scoreController,
                decoration: const InputDecoration(labelText: "Score"),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(gradeRepositoryProvider).deleteCourse(course.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Delete"),
          ),
          ElevatedButton(
            onPressed: () {
              final unit = int.tryParse(unitController.text) ?? 0;
              final score = double.tryParse(scoreController.text) ?? 0.0;
              if (codeController.text.isNotEmpty && unit > 0) {
                ref
                    .read(gradeRepositoryProvider)
                    .updateCourse(course.id, codeController.text, unit, score);
                Navigator.pop(context);
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
