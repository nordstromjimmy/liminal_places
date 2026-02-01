import 'package:flutter/material.dart';
import 'services/scene_service.dart';
import 'screens/start_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load scenes data before running the app
  await SceneService().loadScenes();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liminal Places',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        // ... your theme settings
      ),
      home: const StartScreen(),
    );
  }
}
