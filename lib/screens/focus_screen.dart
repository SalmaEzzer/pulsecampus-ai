import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import '../services/streak_service.dart';
import '../services/supabase_service.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  late int sessionMinutes;
  late int breakMinutes;
  late int dailyGoalHours;
  late int remainingSeconds;

  Timer? timer;
  bool isRunning = false;
  bool sessionSaved = false;
  DateTime? sessionStartedAt;

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const paleGreen = Color(0xFFE4F5EC);
  static const blue = Color(0xFF9BE7F7);
  static const grey = Color(0xFF647067);

  int get totalSeconds => sessionMinutes * 60;

  @override
  void initState() {
    super.initState();
    final aiBox = Hive.box('aiBox');
    sessionMinutes = aiBox.get('focusMinutes', defaultValue: 25);
    breakMinutes = aiBox.get('breakMinutes', defaultValue: 5);
    dailyGoalHours = aiBox.get('dailyGoalHours', defaultValue: 3);
    remainingSeconds = totalSeconds;
  }

  int elapsedSeconds() {
    return totalSeconds - remainingSeconds;
  }

  int elapsedMinutes() {
    final seconds = elapsedSeconds();
    if (seconds < 60) return 0;
    return seconds ~/ 60;
  }

  Future<void> saveFocusSession({bool completed = false}) async {
    if (sessionSaved) return;

    final minutes = completed ? sessionMinutes : elapsedMinutes();
    if (minutes <= 0) return;

    final focusBox = Hive.box('focusBox');
    final endTime = DateTime.now();
    final startTime =
        sessionStartedAt ?? endTime.subtract(Duration(minutes: minutes));
    final session = {
      'date': endTime.toIso8601String(),
      'startedAt': startTime.toIso8601String(),
      'finishedAt': endTime.toIso8601String(),
      'minutes': minutes,
      'type': 'Pomodoro',
      'completed': completed,
    };

    await focusBox.add(session);
    await SupabaseService.instance.syncFocusSession(session);

    sessionSaved = true;

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Text(
          completed
              ? "Focus session completed and saved"
              : "$minutes focus minutes saved",
        ),
      ),
    );
  }

  void startTimer() {
    if (isRunning) return;

    setState(() {
      isRunning = true;
      sessionStartedAt ??= DateTime.now();
    });

    timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      }

      if (remainingSeconds == 0 && !sessionSaved) {
        await saveFocusSession(completed: true);
        stopTimer();
      }
    });
  }

  void stopTimer() {
    timer?.cancel();

    if (!mounted) return;

    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();

    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
      sessionSaved = false;
      sessionStartedAt = null;
    });
  }

  Future<void> finishSession() async {
    timer?.cancel();

    final minutes = elapsedMinutes();
    if (minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: dark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: const Text("Focus for at least 1 minute before saving"),
        ),
      );
      resetTimer();
      return;
    }

    await saveFocusSession(completed: remainingSeconds == 0);

    if (!mounted) return;

    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
      sessionSaved = false;
      sessionStartedAt = null;
    });
  }

  String formatTime() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  int totalFocusMinutes() {
    final focusBox = Hive.box('focusBox');
    var total = 0;

    for (final entry in focusBox.values) {
      final item = Map<String, dynamic>.from(entry);
      total += int.tryParse(item['minutes'].toString()) ?? 0;
    }

    return total;
  }

  int todayFocusMinutes() {
    final focusBox = Hive.box('focusBox');
    final now = DateTime.now();
    var total = 0;

    for (final entry in focusBox.values) {
      final item = Map<String, dynamic>.from(entry);
      final date = DateTime.tryParse(item['date']?.toString() ?? "");
      if (date == null) continue;
      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        total += int.tryParse(item['minutes'].toString()) ?? 0;
      }
    }

    return total;
  }

  String formatMinutes(int minutes) {
    if (minutes < 60) return "${minutes}m";
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return "${hours}h";
    return "${hours}h ${rest}m";
  }

  int focusSessionsCount() {
    return Hive.box('focusBox').length;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds == 0
        ? 0.0
        : (totalSeconds - remainingSeconds) / totalSeconds;
    final sessions = focusSessionsCount();
    final todayMinutes = todayFocusMinutes();
    final liveTodayMinutes =
        todayMinutes + (sessionSaved ? 0 : elapsedMinutes());
    final dailyGoalMinutes = dailyGoalHours * 60;
    final goalProgress = dailyGoalMinutes == 0
        ? 0.0
        : (liveTodayMinutes / dailyGoalMinutes).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 125),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Deep work",
                style: GoogleFonts.plusJakartaSans(
                  color: grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Focus session",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 30),
              _timer(progress, sessions),
              const SizedBox(height: 28),
              _controls(),
              const SizedBox(height: 24),
              _quote(),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      title: "TODAY",
                      value: formatMinutes(liveTodayMinutes),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: "STREAK",
                      value: "${StreakService().currentStreak()}d",
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(title: "SESSIONS", value: "$sessions"),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _goalCard(
                today: formatMinutes(todayMinutes),
                goal: formatMinutes(dailyGoalMinutes),
                progress: goalProgress,
              ),
              const SizedBox(height: 16),
              _sessionStatus(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timer(double progress, int sessions) {
    return Center(
      child: SizedBox(
        width: 258,
        height: 258,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 258,
              height: 258,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 9,
                backgroundColor: paleGreen,
                valueColor: const AlwaysStoppedAnimation(green),
              ),
            ),
            Container(
              width: 218,
              height: 218,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.52),
                shape: BoxShape.circle,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "POMODORO",
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF9AA29B),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  formatTime(),
                  style: GoogleFonts.plusJakartaSans(
                    color: dark,
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Session ${sessions + 1}",
                  style: GoogleFonts.plusJakartaSans(
                    color: grey,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _roundButton(
          icon: Icons.refresh_rounded,
          size: 58,
          color: Colors.white,
          iconColor: dark,
          onTap: resetTimer,
        ),
        const SizedBox(width: 22),
        _roundButton(
          icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          size: 78,
          color: green,
          iconColor: Colors.white,
          iconSize: 42,
          onTap: isRunning ? stopTimer : startTimer,
        ),
        const SizedBox(width: 22),
        _roundButton(
          icon: Icons.check_rounded,
          size: 58,
          color: Colors.white,
          iconColor: dark,
          onTap: finishSession,
        ),
      ],
    );
  }

  Widget _quote() {
    return Center(
      child: Text(
        isRunning
            ? "Stay with one task. The next break is already planned."
            : "Small daily improvements over time lead to stunning results.",
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          color: grey,
          fontSize: 14,
          height: 1.4,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _goalCard({
    required String today,
    required String goal,
    required double progress,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_outlined, color: green, size: 20),
              const SizedBox(width: 8),
              Text(
                "Daily goal",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                "$today / $goal",
                style: GoogleFonts.plusJakartaSans(
                  color: grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFECEDE8),
              color: green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessionStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _whiteCard(),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: blue,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isRunning ? Icons.hourglass_top_rounded : Icons.self_improvement,
              color: dark,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRunning ? "Session in progress" : "Ready for focus",
                  style: GoogleFonts.plusJakartaSans(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRunning
                      ? "$breakMinutes min break after this Pomodoro."
                      : elapsedMinutes() > 0
                      ? "${elapsedMinutes()} min ready to save."
                      : "$sessionMinutes min Pomodoro - $breakMinutes min break.",
                  style: GoogleFonts.plusJakartaSans(
                    color: grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required double size,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
    double iconSize = 28,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    IconData? icon,
  }) {
    return Container(
      height: 82,
      decoration: _whiteCard(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF9AA29B),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: green),
                const SizedBox(width: 3),
              ],
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _whiteCard() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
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
