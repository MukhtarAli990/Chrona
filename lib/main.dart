import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/onboarding_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: ChronaApp(),
    ),
  );
}

class ChronaApp extends StatelessWidget {
  const ChronaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chrona',
      theme: ThemeData(
        // Dark mode only
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE91E63), // Pink accent
          secondary: Color(0xFF4CAF50), // Green
          tertiary: Color(0xFF2196F3), // Blue
          surface: Color(0xFF121212),
          background: Color(0xFF000000),
          onSurface: Color(0xFFFFFFFF),
          onBackground: Color(0xFFFFFFFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF000000),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          foregroundColor: Color(0xFFFFFFFF),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E1E1E),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.dark, // Force dark mode
      home: const OnboardingScreen(),
    );
  }
}
