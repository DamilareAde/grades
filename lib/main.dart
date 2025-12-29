import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// Import our models and their generated schemas
import 'features/dashboard/data/models/course_model.dart';
import 'features/dashboard/data/models/semester_model.dart';

// Import the Home Screen
import 'features/dashboard/presentation/screens/home_screen.dart';

// GLOBAL VARIABLE: We access the DB through this in our Repository
late Isar isarInstance;

void main() async {
  // 1. Ensure Flutter is ready
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Find a safe place on the phone to store the database
  final dir = await getApplicationDocumentsDirectory();

  // 3. Open the Database with our schemas
  // We check if it's already open to prevent errors during hot restart
  if (Isar.instanceNames.isEmpty) {
    isarInstance = await Isar.open(
      [SemesterModelSchema, CourseModelSchema],
      directory: dir.path,
    );
  } else {
    // If already open (e.g. after hot reload), just grab the instance
    isarInstance = Isar.getInstance()!;
  }

  // 4. Run the App wrapped in ProviderScope (Required for Riverpod)
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grade Simulator',
      theme: ThemeData(
        // Using a clean blue theme suitable for Caleb University vibes
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Pointing to the screen we just created
      home: const HomeScreen(),
    );
  }
}
