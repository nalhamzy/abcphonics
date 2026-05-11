// lib/main.dart
//
// ABC Phonics: Letter Sounds — app entry point.
// Local-first: no Firebase, no analytics SDK, no network on startup.
//
// SPEC §3 (architecture), §6 Task 1.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/tokens.dart';
import 'features/home/presentation/home_screen.dart';
import 'providers/mastery_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait lock — primary layout; tablet portrait is acceptable.
  // SPEC §10: no landscape layout in v1.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: kBg,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Increment session counter (proxy retention metric — SPEC §9).
  final prefs = await SharedPreferences.getInstance();
  final sessions = (prefs.getInt('ap_session_count') ?? 0) + 1;
  await prefs.setInt('ap_session_count', sessions);

  runApp(
    const ProviderScope(
      child: AbcPhonicsApp(),
    ),
  );
}

class AbcPhonicsApp extends ConsumerWidget {
  const AbcPhonicsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Warm up mastery provider on app start.
    ref.watch(masteryProvider);

    return MaterialApp(
      title: 'ABC Phonics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          brightness: Brightness.light,
          surface: kBg,
        ),
        // Rounded button defaults for chunky kid-friendly UI.
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kRadiusButton),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: kSpaceL,
              vertical: kSpaceM,
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusCard),
          ),
          color: kPanel,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
