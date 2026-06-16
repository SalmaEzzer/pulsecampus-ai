import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/analytics_service.dart';
import '../services/burnout_service.dart';

class EmotionalAnalyticsScreen extends StatelessWidget {
  const EmotionalAnalyticsScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const peach = Color(0xFFF8D9B8);
  static const blue = Color(0xFF9BE7F7);
  static const grey = Color(0xFF647067);

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final burnout = BurnoutService();

    final avgEnergy = analytics.averageEnergy();
    final avgStress = analytics.averageStress();
    final topMood = analytics.mostCommonMood();
    final totalCheckins = analytics.totalCheckins();
    final moodFrequency = analytics.moodFrequency();
    final score = burnout.burnoutScore();
    final risk = burnout.burnoutRisk();
    final recentMoods = weeklyMoodEntries(analytics);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      title: "Energy",
                      value: "$avgEnergy%",
                      color: green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: "Stress",
                      value: "$avgStress%",
                      color: peach,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      title: "Top mood",
                      value: topMood,
                      color: blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: "Check-ins",
                      value: "$totalCheckins",
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _burnoutCard(score: score, risk: risk),

              const SizedBox(height: 20),

              _weeklyTrend(recentMoods),

              const SizedBox(height: 20),

              _moodFrequencyCard(moodFrequency),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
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
        Expanded(
          child: Text(
            "Emotional Analytics",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      height: 115,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: color == Colors.white ? 0.045 : 0,
            ),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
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
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _burnoutCard({required int score, required String risk}) {
    final progress = score / 100;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Burnout Risk",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "$risk - $score/100",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFECEDE8),
              color: risk == "High"
                  ? const Color(0xFFE57373)
                  : risk == "Medium"
                  ? peach
                  : green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            BurnoutService().recommendation(),
            style: GoogleFonts.plusJakartaSans(
              color: grey,
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _weeklyTrend(List<Map<String, dynamic>> recentMoods) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Last mood trend",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 145,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: recentMoods.map((item) {
                final hasData = item['hasData'] == true;
                final energy = item['energy'] as int;
                final stress = item['stress'] as int;
                final day = item['day'].toString();

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 22,
                        height: hasData
                            ? (energy * 0.9).clamp(4, 95).toDouble()
                            : 4,
                        decoration: BoxDecoration(
                          color: hasData ? green : const Color(0xFFECEDE8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 22,
                        height: hasData
                            ? (stress * 0.45).clamp(4, 50).toDouble()
                            : 4,
                        decoration: BoxDecoration(
                          color: hasData ? peach : const Color(0xFFECEDE8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        day,
                        style: GoogleFonts.plusJakartaSans(
                          color: grey,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _legend(green, "Energy"),
              const SizedBox(width: 16),
              _legend(peach, "Stress"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _moodFrequencyCard(Map<String, int> frequency) {
    if (frequency.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: _whiteCard(),
        child: Text(
          "No mood data yet.",
          style: GoogleFonts.plusJakartaSans(
            color: grey,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final maxValue = frequency.values.reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Mood frequency",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          ...frequency.entries.map((entry) {
            final progress = entry.value / maxValue;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 90,
                    child: Text(
                      entry.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: dark,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFECEDE8),
                        color: green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "${entry.value}",
                    style: GoogleFonts.plusJakartaSans(
                      color: grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _legend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            color: grey,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> weeklyMoodEntries(AnalyticsService analytics) {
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

      if (item == null) {
        return {
          "energy": 0,
          "stress": 0,
          "day": _dayLabel(day),
          "hasData": false,
        };
      }

      return {
        "energy": int.tryParse(item['energy'].toString()) ?? 0,
        "stress": int.tryParse(item['stress'].toString()) ?? 0,
        "day": _dayLabel(day),
        "hasData": true,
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
