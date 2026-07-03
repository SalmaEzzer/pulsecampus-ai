import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import '../services/analytics_service.dart';
import '../services/supabase_service.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  int selectedMood = 0;
  double energy = 0.70;
  double stress = 0.30;

  final TextEditingController journalController = TextEditingController();

  final moods = const [
    ["\u{1F60A}", "Calm"],
    ["\u{1F680}", "Motivated"],
    ["\u{1F635}\u{200D}\u{1F4AB}", "Overwhelmed"],
    ["\u{1F61F}", "Anxious"],
    ["\u{1F634}", "Exhausted"],
    ["\u{1F60C}", "Peaceful"],
  ];

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const blue = Color(0xFF9BE7F7);
  static const peach = Color(0xFFF8D9B8);
  static const grey = Color(0xFF647067);

  @override
  void dispose() {
    journalController.dispose();
    super.dispose();
  }

  Future<void> saveCheckIn() async {
    final moodBox = Hive.box('moodBox');
    final checkIn = {
      'date': DateTime.now().toIso8601String(),
      'mood': moods[selectedMood][1],
      'emoji': moods[selectedMood][0],
      'energy': (energy * 100).round(),
      'stress': (stress * 100).round(),
      'journal': journalController.text.trim(),
    };

    await moodBox.add(checkIn);
    await SupabaseService.instance.syncMoodCheckIn(checkIn);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: const Text('Check-in saved successfully'),
      ),
    );

    journalController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateText = "${now.day}/${now.month}/${now.year}";

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateText,
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF8A928B),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "How are you feeling?",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 24),
              _moodGrid(),
              const SizedBox(height: 22),
              _sliderCard(
                title: "Energy level",
                valueText: "${(energy * 100).round()}% - ${energyLabel()}",
                value: energy,
                activeColor: blue,
                onChanged: (v) => setState(() => energy = v),
              ),
              const SizedBox(height: 16),
              _sliderCard(
                title: "Stress level",
                valueText: "${(stress * 100).round()}% - ${stressLabel()}",
                value: stress,
                activeColor: peach,
                onChanged: (v) => setState(() => stress = v),
              ),
              const SizedBox(height: 16),
              _journalCard(),
              const SizedBox(height: 18),
              _saveButton(),
              const SizedBox(height: 20),
              _weeklyTrend(),
            ],
          ),
        ),
      ),
    );
  }

  String energyLabel() {
    final value = (energy * 100).round();
    if (value >= 75) return "Energetic";
    if (value >= 50) return "Steady";
    if (value >= 30) return "Low";
    return "Drained";
  }

  String stressLabel() {
    final value = (stress * 100).round();
    if (value >= 75) return "High";
    if (value >= 50) return "Elevated";
    if (value >= 25) return "Manageable";
    return "Calm";
  }

  Widget _moodGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: moods.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        final active = selectedMood == index;

        return GestureDetector(
          onTap: () => setState(() => selectedMood = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: active ? green : Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: active ? 0.065 : 0.045),
                  blurRadius: active ? 26 : 22,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(moods[index][0], style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 10),
                Text(
                  moods[index][1],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: active ? Colors.white : dark,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sliderCard({
    required String title,
    required String valueText,
    required double value,
    required Color activeColor,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: _whiteCard(radius: 30),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                valueText,
                style: GoogleFonts.plusJakartaSans(
                  color: grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 9,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: activeColor,
              inactiveTrackColor: const Color(0xFFECEDE8),
              thumbColor: Colors.white,
            ),
            child: Slider(value: value, onChanged: onChanged, min: 0, max: 1),
          ),
        ],
      ),
    );
  }

  Widget _journalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
      decoration: _whiteCard(radius: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Journal note",
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: journalController,
            maxLines: 4,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: "A sentence about today...",
              hintStyle: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFA3AAA4),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveButton() {
    return GestureDetector(
      onTap: saveCheckIn,
      child: Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: green.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.save_outlined, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(
              "Save check-in",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weeklyTrend() {
    final analytics = AnalyticsService();
    final entries = _weeklyMoodEntries(analytics);
    final avgEnergy = analytics.averageEnergyFor(entries);
    final avgStress = analytics.averageStressFor(entries);
    final topMood = analytics.mostCommonMood();
    final trend = _energyTrend(entries);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _whiteCard(radius: 34),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "Weekly mood trend",
                style: GoogleFonts.plusJakartaSans(
                  color: dark,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                trend,
                style: GoogleFonts.plusJakartaSans(
                  color: trend.startsWith("-")
                      ? const Color(0xFFE57373)
                      : green,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          entries.every((item) => item['hasData'] != true)
              ? _emptyTrend()
              : _trendBars(entries),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _miniPill("Top mood", topMood)),
              const SizedBox(width: 8),
              Expanded(child: _miniPill("Avg energy", "$avgEnergy%")),
              const SizedBox(width: 8),
              Expanded(child: _miniPill("Stress", "$avgStress%")),
            ],
          ),
        ],
      ),
    );
  }

  String _energyTrend(List<Map<String, dynamic>> entries) {
    final validEntries = entries
        .where((item) => item['hasData'] == true)
        .toList();
    if (validEntries.length < 2) return "New";

    final first = int.tryParse(validEntries.first['energy'].toString()) ?? 0;
    final last = int.tryParse(validEntries.last['energy'].toString()) ?? 0;
    final delta = last - first;

    if (delta == 0) return "0%";
    return "${delta > 0 ? "+" : ""}$delta%";
  }

  Widget _trendBars(List<Map<String, dynamic>> entries) {
    return SizedBox(
      height: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: entries.map((item) {
          final hasData = item['hasData'] == true;
          final energy = hasData
              ? int.tryParse(item['energy'].toString()) ?? 0
              : 0;
          final date = DateTime.tryParse(item['date']?.toString() ?? "");

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 28,
                  height: hasData
                      ? (energy * 0.95).clamp(8, 105).toDouble()
                      : 8,
                  decoration: BoxDecoration(
                    color: hasData ? green : const Color(0xFFECEDE8),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _dayLabel(date),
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
    );
  }

  Widget _emptyTrend() {
    return Container(
      width: double.infinity,
      height: 130,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3EF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        "Save check-ins to build your weekly trend.",
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          color: grey,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _dayLabel(DateTime? date) {
    if (date == null) return "-";
    const labels = ["M", "T", "W", "T", "F", "S", "S"];
    return labels[date.weekday - 1];
  }

  List<Map<String, dynamic>> _weeklyMoodEntries(AnalyticsService analytics) {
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
      final key = _dateKey(day);
      final item = byDay[key];

      if (item == null) {
        return {'date': day.toIso8601String(), 'hasData': false};
      }

      return {...item, 'hasData': true};
    });
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return "${date.year}-$month-$day";
  }

  Widget _miniPill(String title, String value) {
    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3EF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF8A928B),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              color: dark,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _whiteCard({required double radius}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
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
