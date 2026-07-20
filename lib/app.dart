import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';

class AlljobsHelperApp extends StatelessWidget {
  final bool isOnboarded;
  const AlljobsHelperApp({super.key, required this.isOnboarded});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alljobs Helper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6B3A),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.notoSansBengaliTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF1B6B3A),
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.notoSansBengali(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: isOnboarded ? const HomeScreen() : const OnboardingScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
      },
    );
  }
}
