import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TrackTrainApp());
}

class TrackTrainApp extends StatelessWidget {
  const TrackTrainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrackTrain',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurpleAccent,
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        colorScheme: const ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.amberAccent,
          background: Color(0xFF0F0F1A),
          surface: Color(0xFF151522),
          onBackground: Colors.white,
          onSurface: Colors.white,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: Colors.white,
            fontSize: 22.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          bodyLarge: TextStyle(
            color: Color(0xFFC0C0D0),
            fontSize: 16.0,
          ),
          bodyMedium: TextStyle(
            color: Color(0xFF8E8E9F),
            fontSize: 14.0,
          ),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Colors.deepPurpleAccent,
          selectionColor: Colors.deepPurpleAccent,
          selectionHandleColor: Colors.deepPurpleAccent,
        ),
        appBarTheme: const AppBarTheme(
          color: Colors.transparent,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 0.0,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
