import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/main_screen.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  await Hive.initFlutter();

  await Hive.openBox('moodBox');
  await Hive.openBox('focusBox');
  await Hive.openBox('statsBox');
  await Hive.openBox('aiBox');

  runApp(const PulseCampusApp());
}

class PulseCampusApp extends StatelessWidget {
  const PulseCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    final aiBox = Hive.box('aiBox');
    final onboardingComplete = aiBox.get(
      'onboardingComplete',
      defaultValue: false,
    );

    return MaterialApp(
      title: 'PulseCampus AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF8EF),
        fontFamily: 'Roboto',
      ),
      home: onboardingComplete ? const MainScreen() : const OnboardingScreen(),
    );
  }
}
