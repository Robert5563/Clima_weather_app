import 'package:flutter/material.dart';
import 'package:clima/screens/loading_screen.dart';

/// Main entry point of the Clima weather application
/// This function initializes and runs the Flutter app
void main() => runApp(const MyApp());

/// Root widget of the Clima weather application
/// Configures the MaterialApp with basic settings and sets the initial screen
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Remove the debug banner for a cleaner look in development
      debugShowCheckedModeBanner: false,
      // Set the loading screen as the initial screen
      // This screen will handle location permissions and fetch initial weather data
      home: const LoadingScreen(),
    );
  }
}
