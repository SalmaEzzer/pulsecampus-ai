import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/analytics_service.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);
  static const grey = Color(0xFF647067);

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();

    final checkins = analytics.totalCheckins();
    final sessions = analytics.totalFocusSessions();
    final minutes = analytics.totalFocusMinutes();
    final activeDays = analytics
        .focusMinutesByDate()
        .values
        .where((m) => m > 0)
        .length;

    final totalXp = (checkins * 20) + (sessions * 30) + (activeDays * 15);
    final level = (totalXp ~/ 150) + 1;
    final progress = (totalXp % 150) / 150;
    final nextLevelXp = level * 150;

    final achievements = [
      _Achievement(
        "First Check-in",
        "Save 1 mood check-in",
        checkins,
        1,
        Icons.mood_rounded,
      ),
      _Achievement(
        "Mood Starter",
        "Save 5 mood check-ins",
        checkins,
        5,
        Icons.favorite_rounded,
      ),
      _Achievement(
        "Mindful Week",
        "Save 7 mood check-ins",
        checkins,
        7,
        Icons.calendar_month_rounded,
      ),
      _Achievement(
        "Mood Explorer",
        "Save 20 mood check-ins",
        checkins,
        20,
        Icons.auto_awesome_rounded,
      ),
      _Achievement(
        "First Focus",
        "Complete 1 focus session",
        sessions,
        1,
        Icons.timer_rounded,
      ),
      _Achievement(
        "Deep Worker",
        "Complete 5 focus sessions",
        sessions,
        5,
        Icons.bolt_rounded,
      ),
      _Achievement(
        "Focus Master",
        "Complete 10 focus sessions",
        sessions,
        10,
        Icons.emoji_events_rounded,
      ),
      _Achievement(
        "One Hour Club",
        "Complete 60 focus minutes",
        minutes,
        60,
        Icons.access_time_rounded,
      ),
      _Achievement(
        "Consistent Learner",
        "Study on 3 different days",
        activeDays,
        3,
        Icons.grid_view_rounded,
      ),
      _Achievement(
        "Routine Builder",
        "Study on 7 different days",
        activeDays,
        7,
        Icons.local_fire_department_rounded,
      ),
    ];

    final unlocked = achievements.where((a) => a.unlocked).length;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _backHeader(context),
              const SizedBox(height: 18),
              _levelCard(
                level,
                totalXp,
                nextLevelXp,
                progress,
                unlocked,
                achievements.length,
              ),
              const SizedBox(height: 18),
              Text(
                "Achievements",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              ...achievements.map((a) => _achievementCard(a)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _backHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const CircleAvatar(
            radius: 21,
            backgroundColor: Colors.white,
            child: Icon(Icons.arrow_back_rounded, color: dark),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          "My achievements",
          style: GoogleFonts.plusJakartaSans(
            color: dark,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }

  Widget _levelCard(
    int level,
    int xp,
    int nextXp,
    double progress,
    int unlocked,
    int total,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "LEVEL $level",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "$xp XP",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "$unlocked/$total badges unlocked",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Next level at $nextXp XP",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _achievementCard(_Achievement item) {
    final percent = item.progressPercent;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: item.unlocked ? peach : const Color(0xFFF1F2EE),
            child: Icon(
              item.icon,
              color: item.unlocked ? dark : grey,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    color: grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFECEDE8),
                    color: item.unlocked ? green : blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            item.unlocked ? "Done" : "${item.current}/${item.target}",
            style: GoogleFonts.plusJakartaSans(
              color: item.unlocked ? green : grey,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _Achievement {
  final String title;
  final String subtitle;
  final int current;
  final int target;
  final IconData icon;

  _Achievement(this.title, this.subtitle, this.current, this.target, this.icon);

  bool get unlocked => current >= target;

  double get progressPercent {
    if (target == 0) return 0;
    final value = current / target;
    if (value > 1) return 1;
    if (value < 0) return 0;
    return value;
  }
}
