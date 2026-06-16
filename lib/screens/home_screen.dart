import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import '../services/streak_service.dart';
import 'focus_screen.dart';
import 'heatmap_screen.dart';
import 'insights_screen.dart';
import 'mood_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);
  static const grey = Color(0xFF7A807A);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box moodBox;
  late Box focusBox;
  late Box aiBox;

  Map<String, dynamic>? latestMood;

  @override
  void initState() {
    super.initState();
    moodBox = Hive.box('moodBox');
    focusBox = Hive.box('focusBox');
    aiBox = Hive.box('aiBox');

    if (moodBox.isNotEmpty) {
      latestMood = Map<String, dynamic>.from(moodBox.getAt(moodBox.length - 1));
    }
  }

  int latestEnergy() {
    if (latestMood == null) return 0;
    return int.tryParse(latestMood!['energy'].toString()) ?? 0;
  }

  int latestStress() {
    if (latestMood == null) return 0;
    return int.tryParse(latestMood!['stress'].toString()) ?? 0;
  }

  int averageEnergy() {
    if (moodBox.isEmpty) return 0;
    var total = 0;
    for (final entry in moodBox.values) {
      final item = Map<String, dynamic>.from(entry);
      total += int.tryParse(item['energy'].toString()) ?? 0;
    }
    return (total / moodBox.length).round();
  }

  int averageStress() {
    if (moodBox.isEmpty) return 0;
    var total = 0;
    for (final entry in moodBox.values) {
      final item = Map<String, dynamic>.from(entry);
      total += int.tryParse(item['stress'].toString()) ?? 0;
    }
    return (total / moodBox.length).round();
  }

  int totalFocusMinutes() {
    var total = 0;
    for (final entry in focusBox.values) {
      final item = Map<String, dynamic>.from(entry);
      total += int.tryParse(item['minutes'].toString()) ?? 0;
    }
    return total;
  }

  String formatMinutes(int minutes) {
    if (minutes < 60) return "${minutes}m";
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return "${h}h";
    return "${h}h ${m}m";
  }

  String burnoutRisk() {
    if (moodBox.isEmpty) return "No data";
    final stress = averageStress();
    final energy = averageEnergy();

    if (stress >= 70 && energy <= 40) return "High";
    if (stress >= 50 || energy <= 45) return "Medium";
    return "Low";
  }

  String aiAdvice() {
    final advice = aiBox.get('lastAdvice');
    if (advice == null || advice.toString().trim().isEmpty) {
      return "Generate an AI insight to get a suggestion based on your real mood and focus data.";
    }
    return advice.toString();
  }

  String coachMessage() {
    if (latestMood == null) {
      return "Start with a quick check-in so PulseCampus can personalize your day.";
    }

    final energy = latestEnergy();
    final stress = latestStress();

    if (stress >= 70 && energy <= 40) {
      return "Stress is high and energy is low. Start gently and protect recovery time.";
    }
    if (stress >= 70) {
      return "Stress looks high today. Try a short pause before your next task.";
    }
    if (energy <= 35) {
      return "Energy is low. Start with one light task or take a recovery break.";
    }
    return "Energy is steady. Good time for deep work before lunch.";
  }

  void openMood() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MoodScreen()),
    );
  }

  void openFocus() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FocusScreen()),
    );
  }

  void openAi() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InsightsScreen()),
    );
  }

  void openHeatmap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HeatmapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emoji = latestMood?['emoji']?.toString() ?? "\u{1F331}";
    final mood = latestMood?['mood']?.toString() ?? "No mood yet";
    final focusMinutes = totalFocusMinutes();
    final dailyGoalHours = aiBox.get('dailyGoalHours', defaultValue: 3);
    final dailyGoalMinutes = dailyGoalHours * 60;
    final progress = dailyGoalMinutes == 0
        ? 0.0
        : (focusMinutes / dailyGoalMinutes).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: HomeScreen.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 125),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 22),
              _moodCard(emoji: emoji, mood: mood, message: coachMessage()),
              const SizedBox(height: 20),
              _focusTile(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _colorMetric(
                      icon: Icons.local_fire_department_outlined,
                      title: "Streak",
                      value: "${StreakService().currentStreak()} days",
                      subtitle: moodBox.isEmpty ? "Start today" : "Keep going",
                      color: HomeScreen.peach,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _colorMetric(
                      icon: Icons.battery_5_bar_rounded,
                      title: "Emotional energy",
                      value: "${averageEnergy()}%",
                      subtitle: moodBox.isEmpty
                          ? "No data yet"
                          : "Based on check-ins",
                      color: HomeScreen.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _studyProgress(
                totalFocus: formatMinutes(focusMinutes),
                dailyGoal: formatMinutes(dailyGoalMinutes),
                progress: progress,
              ),
              const SizedBox(height: 20),
              _aiCoach(aiAdvice()),
              const SizedBox(height: 20),
              _todaySummary(),
              const SizedBox(height: 22),
              Center(
                child: GestureDetector(
                  onTap: openHeatmap,
                  child: Text(
                    "View productivity heatmap ->",
                    style: GoogleFonts.plusJakartaSans(
                      color: HomeScreen.green,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final now = DateTime.now();
    final dateText = "${now.day}/${now.month}/${now.year}";
    final username = aiBox.get('username', defaultValue: 'Student').toString();
    final initial = username.trim().isEmpty
        ? "S"
        : username.trim()[0].toUpperCase();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateText,
                style: GoogleFonts.plusJakartaSans(
                  color: HomeScreen.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Hey $username \u{1F44B}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: HomeScreen.dark,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: openAi,
          child: const CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.notifications_none_rounded,
              color: HomeScreen.dark,
              size: 21,
            ),
          ),
        ),
        const SizedBox(width: 10),
        CircleAvatar(
          radius: 21,
          backgroundColor: HomeScreen.green,
          child: Text(
            initial,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _moodCard({
    required String emoji,
    required String mood,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HomeScreen.green,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: HomeScreen.green.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "TODAY'S MOOD",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 38)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  mood,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: openMood,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                moodBox.isEmpty ? "Check in ->" : "Update mood ->",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _focusTile() {
    final minutes = aiBox.get('focusMinutes', defaultValue: 25);

    return GestureDetector(
      onTap: openFocus,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: _whiteCard(radius: 36),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: HomeScreen.blue,
              child: Icon(
                Icons.play_arrow_rounded,
                color: HomeScreen.dark,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Start focus session",
                    style: GoogleFonts.plusJakartaSans(
                      color: HomeScreen.dark,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$minutes min - Pomodoro",
                    style: GoogleFonts.plusJakartaSans(
                      color: HomeScreen.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: HomeScreen.grey),
          ],
        ),
      ),
    );
  }

  Widget _colorMetric({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      height: 130,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: HomeScreen.dark, size: 20),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: HomeScreen.grey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: HomeScreen.dark,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: HomeScreen.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _studyProgress({
    required String totalFocus,
    required String dailyGoal,
    required double progress,
  }) {
    return GestureDetector(
      onTap: openFocus,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: _whiteCard(radius: 34),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: HomeScreen.green,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Study progress",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: HomeScreen.dark,
                    ),
                  ),
                ),
                Text(
                  "This week",
                  style: GoogleFonts.plusJakartaSans(
                    color: HomeScreen.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  totalFocus,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 30,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: HomeScreen.dark,
                  ),
                ),
                const SizedBox(width: 5),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    "/$dailyGoal",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: HomeScreen.grey,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFECEDE8),
                color: HomeScreen.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiCoach(String message) {
    return GestureDetector(
      onTap: openAi,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: HomeScreen.blue,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "AI COACH",
                  style: GoogleFonts.plusJakartaSans(
                    color: HomeScreen.dark.withValues(alpha: 0.65),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: HomeScreen.dark,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              "\"$message\"",
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: HomeScreen.dark,
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              "See suggestions ->",
              style: GoogleFonts.plusJakartaSans(
                color: HomeScreen.dark,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _todaySummary() {
    final risk = burnoutRisk();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(radius: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Today's data",
                  style: GoogleFonts.plusJakartaSans(
                    color: HomeScreen.dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                risk,
                style: GoogleFonts.plusJakartaSans(
                  color: risk == "High"
                      ? const Color(0xFFE57373)
                      : risk == "Medium"
                      ? const Color(0xFFD69A55)
                      : HomeScreen.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _summaryRow("Stress today", "${latestStress()}%"),
          const SizedBox(height: 10),
          _summaryRow("Average stress", "${averageStress()}%"),
          const SizedBox(height: 10),
          _summaryRow("Mood check-ins", "${moodBox.length}"),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: HomeScreen.grey,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            color: HomeScreen.dark,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  BoxDecoration _whiteCard({required double radius}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.045),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ],
    );
  }
}
