import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/grade_providers.dart';
import '../../data/models/semester_model.dart';
import '../../domain/logic/gpa_calculator.dart';
import '../widgets/gpa_chart.dart'; // IMPORT THE CHART
import 'course_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the live stream of Semesters
    final semestersAsyncValue = ref.watch(semestersStreamProvider);

    return semestersAsyncValue.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
      data: (semesters) {
        // --- 1. PRE-CALCULATE EVERYTHING ---
        double totalPoints = 0;
        int totalUnits = 0;

        for (var semester in semesters) {
          for (var course in semester.courses) {
            int point = GpaCalculator.getPoint(course.score);
            totalPoints += (course.creditUnit * point);
            totalUnits += course.creditUnit;
          }
        }

        final cgpa = totalUnits == 0 ? 0.0 : totalPoints / totalUnits;

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: const Text("My Academic Record",
                style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            titleTextStyle: const TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.bold),
            actions: [
              // CALCULATOR ICON (Top Right)
              IconButton(
                icon: const Icon(Icons.calculate_outlined,
                    color: Colors.blue, size: 28),
                tooltip: "Simulate Target GPA",
                onPressed: () =>
                    _showSimulatorDialog(context, cgpa, totalUnits),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              // --- 2. BIG SUMMARY CARD ---
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade800, Colors.blue.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.blue.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 5)),
                  ],
                ),
                child: Column(
                  children: [
                    const Text("Current CGPA",
                        style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(
                      cgpa.toStringAsFixed(2),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getClassOfDegree(cgpa),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // --- 3. THE CHART (New!) ---
              if (semesters.isNotEmpty) GpaChart(semesters: semesters),

              // --- 4. LIST OF SEMESTERS ---
              Expanded(
                child: semesters.isEmpty
                    ? const Center(
                        child: Text("No semesters yet. Tap + to start."))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: semesters.length,
                        itemBuilder: (context, index) {
                          final semester = semesters[index];
                          // Calculate GPA for just this semester
                          final semesterGpa = GpaCalculator.calculate(
                              semester.courses.toList());

                          return Card(
                            elevation: 0,
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.school,
                                    color: Colors.blue),
                              ),
                              title: Text(semester.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              subtitle:
                                  Text("${semester.courses.length} Courses"),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text("GPA",
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.grey)),
                                  Text(
                                    semesterGpa.toStringAsFixed(2),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          CourseScreen(semester: semester)),
                                );
                              },
                              // LONG PRESS TO DELETE
                              onLongPress: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Delete Semester?"),
                                    content: const Text(
                                        "This will delete all courses inside it too. Action cannot be undone."),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("Cancel")),
                                      TextButton(
                                        onPressed: () {
                                          ref
                                              .read(gradeRepositoryProvider)
                                              .deleteSemester(semester.id);
                                          Navigator.pop(context);
                                        },
                                        style: TextButton.styleFrom(
                                            foregroundColor: Colors.red),
                                        child: const Text("Delete"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddDialog(context, ref),
            backgroundColor: Colors.blue.shade800,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  // --- HELPER LOGIC ---

  String _getClassOfDegree(double cgpa) {
    if (cgpa >= 4.5) return "First Class Honors 🏆";
    if (cgpa >= 3.5) return "Second Class Upper";
    if (cgpa >= 2.4) return "Second Class Lower";
    if (cgpa >= 1.5) return "Third Class";
    return "Probation";
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Semester"),
        content: TextField(
          controller: controller,
          decoration:
              const InputDecoration(hintText: "e.g. 400L Second Semester"),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref.read(gradeRepositoryProvider).addSemester(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // --- SIMULATOR DIALOGS ---

  void _showSimulatorDialog(
      BuildContext context, double currentCgpa, int currentUnits) {
    final targetController = TextEditingController();
    final unitsController = TextEditingController();

    unitsController.text = "30"; // Default Suggestion

    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("CGPA Target Simulator 🎯"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Current CGPA: ${currentCgpa.toStringAsFixed(2)}"),
                Text("Units Taken: $currentUnits"),
                const SizedBox(height: 15),
                TextField(
                  controller: targetController,
                  decoration: const InputDecoration(
                      labelText: "Target CGPA (e.g. 4.50)",
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: unitsController,
                  decoration: const InputDecoration(
                      labelText: "Remaining Units (e.g. 30)",
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel")),
              ElevatedButton(
                onPressed: () {
                  final target = double.tryParse(targetController.text) ?? 0.0;
                  final remaining = int.tryParse(unitsController.text) ?? 0;

                  if (target > 0 && remaining > 0) {
                    final required = GpaCalculator.calculateRequiredGpa(
                      currentCgpa: currentCgpa,
                      currentUnits: currentUnits,
                      targetCgpa: target,
                      remainingUnits: remaining,
                    );
                    Navigator.pop(context);
                    _showResultDialog(context, required, target);
                  }
                },
                child: const Text("Calculate"),
              ),
            ],
          );
        });
  }

  void _showResultDialog(
      BuildContext context, double requiredGpa, double target) {
    String message;
    Color color;

    if (requiredGpa > 5.0) {
      message =
          "Impossible 😢\nYou would need a GPA of ${requiredGpa.toStringAsFixed(2)}, which is over 5.0.";
      color = Colors.red;
    } else if (requiredGpa <= 0) {
      message =
          "You already hit it! 🎉\nEven with 0.0 GPA, you will stay above $target.";
      color = Colors.green;
    } else {
      message =
          "You need a GPA of\n${requiredGpa.toStringAsFixed(2)}\nfor your remaining semesters.";
      color = Colors.blue;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("To hit $target..."),
        content: Text(message,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color),
            textAlign: TextAlign.center),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("OK"))
        ],
      ),
    );
  }
}
