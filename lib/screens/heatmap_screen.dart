import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/analytics_service.dart';

class HeatmapScreen extends StatelessWidget {
  const HeatmapScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const grey = Color(0xFF647067);
  static const pale = Color(0xFFECEDE8);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);

  String dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Color intensityColor(int minutes) {
    if (minutes == 0) return pale;
    if (minutes < 25) return green.withValues(alpha: 0.35);
    if (minutes < 50) return green.withValues(alpha: 0.55);
    if (minutes < 100) return green.withValues(alpha: 0.78);
    return green;
  }

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final focusByDate = analytics.focusMinutesByDate();

    final today = DateTime.now();
    final days = List.generate(84, (index) {
      return today.subtract(Duration(days: 83 - index));
    });

    final activeDays = days
        .where((day) => (focusByDate[dateKey(day)] ?? 0) > 0)
        .length;
    final totalMinutes = analytics.totalFocusMinutes();
    final sessions = analytics.totalFocusSessions();
    final consistency = ((activeDays / 84) * 100).round();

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
                      title: "Focus time",
                      value: formatMinutes(totalMinutes),
                      color: green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: "Sessions",
                      value: "$sessions",
                      color: blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      title: "Active days",
                      value: "$activeDays",
                      color: peach,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: "Consistency",
                      value: "$consistency%",
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: _whiteCard(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Last 12 weeks",
                      style: GoogleFonts.plusJakartaSans(
                        color: dark,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Each square represents focus minutes completed that day.",
                      style: GoogleFonts.plusJakartaSans(
                        color: grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: days.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 12,
                            mainAxisSpacing: 7,
                            crossAxisSpacing: 7,
                          ),
                      itemBuilder: (context, index) {
                        final date = days[index];
                        final minutes = focusByDate[dateKey(date)] ?? 0;

                        return Tooltip(
                          message:
                              "${date.day}/${date.month}/${date.year} - $minutes min",
                          child: Container(
                            decoration: BoxDecoration(
                              color: intensityColor(minutes),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Text(
                          "Less",
                          style: GoogleFonts.plusJakartaSans(
                            color: grey,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _legendBox(pale),
                        _legendBox(green.withValues(alpha: 0.35)),
                        _legendBox(green.withValues(alpha: 0.55)),
                        _legendBox(green.withValues(alpha: 0.78)),
                        _legendBox(green),
                        const SizedBox(width: 8),
                        Text(
                          "More",
                          style: GoogleFonts.plusJakartaSans(
                            color: grey,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: _whiteCard(),
                child: Text(
                  activeDays == 0
                      ? "Complete a focus session to start building your productivity pattern."
                      : "You studied on $activeDays days in the last 12 weeks. Keep your routine consistent with small daily focus sessions.",
                  style: GoogleFonts.plusJakartaSans(
                    color: dark,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatMinutes(int minutes) {
    if (minutes < 60) return "${minutes}m";
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return "${h}h";
    return "${h}h ${m}m";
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
            "Productivity Heatmap",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 26,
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
      height: 105,
      padding: const EdgeInsets.all(16),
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

  Widget _legendBox(Color color) {
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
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
