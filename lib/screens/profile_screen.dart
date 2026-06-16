import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import '../services/analytics_service.dart';
import '../services/burnout_service.dart';
import '../services/streak_service.dart';
import 'achievements_screen.dart';
import 'emotional_analytics_screen.dart';
import 'heatmap_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);
  static const grey = Color(0xFF647067);

  int xp(AnalyticsService analytics) {
    final checkins = analytics.totalCheckins();
    final sessions = analytics.totalFocusSessions();
    final activeDays = analytics.focusMinutesByDate().values.where((m) => m > 0).length;

    return (checkins * 20) + (sessions * 30) + (activeDays * 15);
  }

  int level(AnalyticsService analytics) {
    return (xp(analytics) ~/ 150) + 1;
  }

  int badges(AnalyticsService analytics) {
    final checkins = analytics.totalCheckins();
    final sessions = analytics.totalFocusSessions();
    final minutes = analytics.totalFocusMinutes();
    final activeDays = analytics.focusMinutesByDate().values.where((m) => m > 0).length;

    var count = 0;
    if (checkins >= 1) count++;
    if (checkins >= 5) count++;
    if (checkins >= 7) count++;
    if (checkins >= 20) count++;
    if (sessions >= 1) count++;
    if (sessions >= 5) count++;
    if (sessions >= 10) count++;
    if (minutes >= 60) count++;
    if (activeDays >= 3) count++;
    if (activeDays >= 7) count++;
    return count;
  }

  String focusHoursText(AnalyticsService analytics) {
    final minutes = analytics.totalFocusMinutes();
    if (minutes < 60) return "${minutes}m";
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return "${hours}h";
    return "${hours}h";
  }

  String scholarTitle(AnalyticsService analytics) {
    final risk = BurnoutService().burnoutRisk();
    final topMood = analytics.mostCommonMood();

    if (risk == "High") return "Recovery Scholar";
    if (topMood == "Motivated") return "Focused Scholar";
    if (topMood == "Calm") return "Calm Scholar";
    if (topMood == "Peaceful") return "Calm Scholar";
    if (topMood == "Exhausted") return "Resilient Scholar";
    if (topMood == "Overwhelmed") return "Growing Scholar";
    return "Mindful Scholar";
  }

  String username(Box aiBox) {
    return aiBox.get('username', defaultValue: 'Student').toString();
  }

  List<Map<String, String>> moodHistory(AnalyticsService analytics) {
    final entries = analytics.moodEntries();
    final byDay = <String, Map<String, dynamic>>{};

    for (final item in entries) {
      final date = DateTime.tryParse(item['date']?.toString() ?? "");
      if (date == null) continue;
      byDay[_dateKey(date)] = item;
    }

    final today = DateTime.now();
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      final item = byDay[_dateKey(day)];

      return {
        "emoji": item?['emoji']?.toString() ?? "\u{1F331}",
        "day": _dayLabel(day),
      };
    });
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return "${date.year}-$month-$day";
  }

  String _dayLabel(DateTime date) {
    const labels = ["M", "T", "W", "T", "F", "S", "S"];
    return labels[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final aiBox = Hive.box('aiBox');

    final name = username(aiBox);
    final initial = name.trim().isEmpty ? "S" : name.trim()[0].toUpperCase();
    final userLevel = level(analytics);
    final userXp = xp(analytics);
    final userBadges = badges(analytics);
    final title = scholarTitle(analytics);
    final history = moodHistory(analytics);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 170),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 18),
              _profileCard(
                initial: initial,
                name: name,
                level: userLevel,
                xp: userXp,
                title: title,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                      icon: Icons.access_time_rounded,
                      value: focusHoursText(analytics),
                      label: "Focus time",
                      color: blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statBox(
                      icon: Icons.local_fire_department_outlined,
                      value: "${StreakService().currentStreak()}d",
                      label: "Streak",
                      color: peach,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statBox(
                      icon: Icons.emoji_events_outlined,
                      value: "$userBadges",
                      label: "Badges",
                      color: green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _moodHistoryCard(history),
              const SizedBox(height: 18),
              _menuCard(context, analytics, userBadges),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            "Profile",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
          child: const CircleAvatar(
            radius: 21,
            backgroundColor: Colors.white,
            child: Icon(Icons.settings_rounded, color: dark, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _profileCard({
    required String initial,
    required String name,
    required int level,
    required int xp,
    required String title,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: _whiteCard(),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
            child: Center(
              child: Text(
                initial,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "PulseCampus Student",
            style: GoogleFonts.plusJakartaSans(
              color: grey,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              "Level $level - $title",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: green,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "$xp XP",
            style: GoogleFonts.plusJakartaSans(
              color: grey,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      height: 105,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: dark, size: 20),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: grey,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodHistoryCard(List<Map<String, String>> history) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Mood history",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: history.map((item) {
              return _MoodDay(
                emoji: item['emoji']!,
                day: item['day']!,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(BuildContext context, AnalyticsService analytics, int userBadges) {
    return Container(
      width: double.infinity,
      decoration: _whiteCard(),
      child: Column(
        children: [
          _menuRow(
            title: "My achievements",
            subtitle: "$userBadges unlocked",
            icon: Icons.emoji_events_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AchievementsScreen()),
              );
            },
          ),
          _divider(),
          _menuRow(
            title: "Productivity heatmap",
            subtitle: "${analytics.totalFocusSessions()} focus sessions",
            icon: Icons.grid_view_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HeatmapScreen()),
              );
            },
          ),
          _divider(),
          _menuRow(
            title: "Emotional analytics",
            subtitle: "${analytics.totalCheckins()} mood check-ins",
            icon: Icons.insights_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmotionalAnalyticsScreen()),
              );
            },
          ),
          _divider(),
          _menuRow(
            title: "Settings & privacy",
            subtitle: "Profile, preferences, data",
            icon: Icons.settings_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _menuRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: green, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      color: dark,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      color: grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A928B)),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      color: const Color(0xFFECEDE8),
    );
  }

  BoxDecoration _whiteCard() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(34),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.045),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }
}

class _MoodDay extends StatelessWidget {
  const _MoodDay({required this.emoji, required this.day});

  final String emoji;
  final String day;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 23)),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.plusJakartaSans(
            color: ProfileScreen.grey,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
