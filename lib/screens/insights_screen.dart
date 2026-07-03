import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import '../services/analytics_service.dart';
import '../services/burnout_service.dart';
import '../services/gemini_service.dart';
import '../services/supabase_service.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);
  static const grey = Color(0xFF647067);

  String aiAdvice =
      "Generate a recommendation based on your mood, focus, and burnout data.";
  String weeklyReport =
      "Generate a weekly report to summarize your student wellbeing patterns.";
  String dailyPlan = "Generate a practical study plan for today.";

  bool loadingAdvice = false;
  bool loadingReport = false;
  bool loadingPlan = false;

  String buildMoodSummary(AnalyticsService analytics) {
    final moods = analytics.lastMoods(7);

    if (moods.isEmpty) {
      return "No mood check-ins yet.";
    }

    return moods
        .map((item) {
          return '''
Mood: ${item['mood']}
Energy: ${item['energy']}
Stress: ${item['stress']}
Journal: ${item['journal']}
Date: ${item['date']}
''';
        })
        .join('\n---\n');
  }

  String buildFocusSummary(AnalyticsService analytics) {
    final sessions = analytics.lastFocusSessions(7);

    if (sessions.isEmpty) {
      return "No focus sessions yet.";
    }

    return sessions
        .map((item) {
          return '''
Minutes: ${item['minutes']}
Type: ${item['type']}
Completed: ${item['completed']}
Date: ${item['date']}
Started: ${item['startedAt'] ?? 'Unknown'}
Finished: ${item['finishedAt'] ?? 'Unknown'}
''';
        })
        .join('\n---\n');
  }

  Future<void> generateAdvice() async {
    final analytics = AnalyticsService();
    final burnout = BurnoutService();

    setState(() => loadingAdvice = true);

    final advice = await GeminiService().generateFullInsight(
      moodSummary: buildMoodSummary(analytics),
      focusSummary: buildFocusSummary(analytics),
      burnoutScore: burnout.burnoutScore(),
      burnoutRisk: burnout.burnoutRisk(),
    );

    await Hive.box('aiBox').put('lastAdvice', advice);
    await SupabaseService.instance.saveAiResult(
      type: 'personal_recommendation',
      content: advice,
    );

    if (!mounted) return;

    setState(() {
      aiAdvice = advice;
      loadingAdvice = false;
    });
  }

  Future<void> generateDailyPlan() async {
    final analytics = AnalyticsService();
    final burnout = BurnoutService();

    setState(() => loadingPlan = true);

    final plan = await GeminiService().generateDailyPlan(
      moodSummary: buildMoodSummary(analytics),
      focusSummary: buildFocusSummary(analytics),
      burnoutScore: burnout.burnoutScore(),
      burnoutRisk: burnout.burnoutRisk(),
    );

    await Hive.box('aiBox').put('dailyPlan', plan);
    await SupabaseService.instance.saveAiResult(
      type: 'daily_plan',
      content: plan,
    );

    if (!mounted) return;

    setState(() {
      dailyPlan = plan;
      loadingPlan = false;
    });
  }

  Future<void> generateWeeklyReport() async {
    final analytics = AnalyticsService();
    final burnout = BurnoutService();

    setState(() => loadingReport = true);

    final report = await GeminiService().generateWeeklyReport(
      moodSummary: buildMoodSummary(analytics),
      focusSummary: buildFocusSummary(analytics),
      burnoutScore: burnout.burnoutScore(),
      burnoutRisk: burnout.burnoutRisk(),
    );

    await Hive.box('aiBox').put('weeklyReport', report);
    await SupabaseService.instance.saveAiResult(
      type: 'weekly_report',
      content: report,
    );

    if (!mounted) return;

    setState(() {
      weeklyReport = report;
      loadingReport = false;
    });
  }

  @override
  void initState() {
    super.initState();

    final aiBox = Hive.box('aiBox');
    aiAdvice = aiBox.get('lastAdvice', defaultValue: aiAdvice);
    weeklyReport = aiBox.get('weeklyReport', defaultValue: weeklyReport);
    dailyPlan = aiBox.get('dailyPlan', defaultValue: dailyPlan);
  }

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final burnout = BurnoutService();
    final hasMoodData = analytics.totalCheckins() > 0;
    final hasFocusData = analytics.totalFocusSessions() > 0;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 125),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _badge(),
              const SizedBox(height: 14),
              Text(
                "Today's suggestions",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Gentle Gemini nudges based on your mood, focus, and energy patterns.",
                style: GoogleFonts.plusJakartaSans(
                  color: grey,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _smallStat(
                      title: "Energy",
                      value: "${analytics.averageEnergy()}%",
                      color: green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _smallStat(
                      title: "Burnout",
                      value: burnout.burnoutRisk(),
                      color: peach,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (!hasMoodData && !hasFocusData) _emptyState(),
              _coachCard(
                icon: Icons.auto_awesome_rounded,
                iconColor: blue,
                title: "Personal recommendation",
                tag: "Coach",
                text: loadingAdvice
                    ? "Generating your recommendation..."
                    : aiAdvice,
                loading: loadingAdvice,
                buttonText: "Generate",
                onTap: loadingAdvice ? null : generateAdvice,
              ),
              const SizedBox(height: 14),
              _coachCard(
                icon: Icons.event_note_rounded,
                iconColor: green,
                title: "Daily study plan",
                tag: "Focus",
                text: loadingPlan ? "Building today's plan..." : dailyPlan,
                loading: loadingPlan,
                buttonText: "Plan day",
                onTap: loadingPlan ? null : generateDailyPlan,
              ),
              const SizedBox(height: 14),
              _coachCard(
                icon: Icons.insights_rounded,
                iconColor: peach,
                title: "Weekly wellbeing report",
                tag: "Report",
                text: loadingReport ? "Writing weekly report..." : weeklyReport,
                loading: loadingReport,
                buttonText: "Generate",
                onTap: loadingReport ? null : generateWeeklyReport,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: green, size: 14),
          const SizedBox(width: 5),
          Text(
            "AI COACH",
            style: GoogleFonts.plusJakartaSans(
              color: green,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallStat({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      height: 98,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: grey,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: _whiteCard(),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: blue,
            child: Icon(Icons.info_outline_rounded, color: dark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              "Add a mood check-in or complete a focus session for stronger Gemini suggestions.",
              style: GoogleFonts.plusJakartaSans(
                color: grey,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coachCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String tag,
    required String text,
    required bool loading,
    required String buttonText,
    required VoidCallback? onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: iconColor,
                child: Icon(icon, color: dark, size: 23),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _tag(tag),
            ],
          ),
          const SizedBox(height: 14),
          loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(
                    minHeight: 5,
                    backgroundColor: Color(0xFFECEDE8),
                    color: green,
                  ),
                )
              : Text(
                  _previewText(text),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.plusJakartaSans(
                    color: grey,
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 14,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: onTap == null ? const Color(0xFFECEDE8) : green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    loading ? "Loading" : buttonText,
                    style: GoogleFonts.plusJakartaSans(
                      color: onTap == null ? grey : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Text(
                "Saved locally",
                style: GoogleFonts.plusJakartaSans(
                  color: grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!loading)
                GestureDetector(
                  onTap: () => _showFullResponse(title, text),
                  child: Text(
                    "Read full",
                    style: GoogleFonts.plusJakartaSans(
                      color: green,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _previewText(String text) {
    final cleaned = text.trim().replaceAll(RegExp(r'\n{3,}'), '\n\n');
    if (cleaned.length <= 180) return cleaned;
    return cleaned.substring(0, 180).trim();
  }

  void _showFullResponse(String title, String text) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.38,
          maxChildSize: 0.92,
          builder: (context, controller) {
            return Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
              decoration: const BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D8CF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      color: dark,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: controller,
                      child: Text(
                        text.trim(),
                        style: GoogleFonts.plusJakartaSans(
                          color: grey,
                          fontSize: 15,
                          height: 1.55,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F1EC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          color: grey,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  BoxDecoration _whiteCard() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(32),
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
