import 'package:flutter/material.dart';

import 'focus_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'mood_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final pages = const [
    HomeScreen(),
    MoodScreen(),
    FocusScreen(),
    InsightsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      body: pages[selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home_rounded, "Home", 0),
            navItem(Icons.mood_rounded, "Mood", 1),
            navItem(Icons.timer_rounded, "Focus", 2),
            navItem(Icons.auto_awesome_rounded, "AI", 3),
            navItem(Icons.person_outline_rounded, "You", 4),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    final selected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: selected ? 64 : 48,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF79D09C) : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? Colors.white : const Color(0xFF647067),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : const Color(0xFF647067),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
