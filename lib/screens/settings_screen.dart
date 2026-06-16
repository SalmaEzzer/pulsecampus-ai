import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const bg = Color(0xFFFAF8EF);
  static const dark = Color(0xFF0B241B);
  static const green = Color(0xFF79D09C);
  static const grey = Color(0xFF647067);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Box aiBox;
  late TextEditingController nameController;

  bool dailyReminder = true;
  bool quietHours = true;
  bool anonymousAnalytics = true;
  int focusMinutes = 25;
  int breakMinutes = 5;
  int dailyGoalHours = 3;

  @override
  void initState() {
    super.initState();
    aiBox = Hive.box('aiBox');

    nameController = TextEditingController(
      text: aiBox.get('username', defaultValue: 'Student').toString(),
    );

    dailyReminder = aiBox.get('dailyReminder', defaultValue: true);
    quietHours = aiBox.get('quietHours', defaultValue: true);
    anonymousAnalytics = aiBox.get('anonymousAnalytics', defaultValue: true);
    focusMinutes = aiBox.get('focusMinutes', defaultValue: 25);
    breakMinutes = aiBox.get('breakMinutes', defaultValue: 5);
    dailyGoalHours = aiBox.get('dailyGoalHours', defaultValue: 3);
  }

  Future<void> saveName() async {
    await aiBox.put('username', nameController.text.trim());

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Profile name saved")));
  }

  Future<void> updateSetting(String key, bool value) async {
    await aiBox.put(key, value);
    setState(() {});
  }

  Future<void> updateNumberSetting(String key, int value) async {
    await aiBox.put(key, value);
    setState(() {});
  }

  Future<void> clearLocalData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Clear local data?"),
          content: const Text(
            "This deletes mood check-ins, focus sessions, stats, and saved AI responses on this device.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Clear"),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await Hive.box('moodBox').clear();
    await Hive.box('focusBox').clear();
    await Hive.box('statsBox').clear();
    await aiBox.delete('lastAdvice');
    await aiBox.delete('weeklyReport');
    await aiBox.delete('dailyPlan');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Local data cleared")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SettingsScreen.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 24),

              _sectionTitle("PROFILE"),
              _card(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Display name",
                        labelStyle: GoogleFonts.plusJakartaSans(
                          color: SettingsScreen.grey,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: saveName,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: SettingsScreen.green,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Center(
                          child: Text(
                            "Save name",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _sectionTitle("NOTIFICATIONS"),
              _card(
                child: Column(
                  children: [
                    _switchRow(
                      title: "Daily mood reminder",
                      subtitle: "At 8:00 PM",
                      value: dailyReminder,
                      onChanged: (v) {
                        setState(() => dailyReminder = v);
                        updateSetting('dailyReminder', v);
                      },
                    ),
                    _divider(),
                    _switchRow(
                      title: "Quiet hours",
                      subtitle: "10 PM - 7 AM",
                      value: quietHours,
                      onChanged: (v) {
                        setState(() => quietHours = v);
                        updateSetting('quietHours', v);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _sectionTitle("STUDY PREFERENCES"),
              _card(
                child: Column(
                  children: [
                    _numberRow(
                      title: "Focus session",
                      value: focusMinutes,
                      suffix: "min",
                      min: 10,
                      max: 90,
                      step: 5,
                      onChanged: (value) {
                        focusMinutes = value;
                        updateNumberSetting('focusMinutes', value);
                      },
                    ),
                    _divider(),
                    _numberRow(
                      title: "Break length",
                      value: breakMinutes,
                      suffix: "min",
                      min: 3,
                      max: 30,
                      step: 1,
                      onChanged: (value) {
                        breakMinutes = value;
                        updateNumberSetting('breakMinutes', value);
                      },
                    ),
                    _divider(),
                    _numberRow(
                      title: "Daily goal",
                      value: dailyGoalHours,
                      suffix: "h",
                      min: 1,
                      max: 12,
                      step: 1,
                      onChanged: (value) {
                        dailyGoalHours = value;
                        updateNumberSetting('dailyGoalHours', value);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _sectionTitle("PRIVACY"),
              _card(
                child: Column(
                  children: [
                    _switchRow(
                      title: "Share anonymous analytics",
                      subtitle: "Helps improve the app",
                      value: anonymousAnalytics,
                      onChanged: (v) {
                        setState(() => anonymousAnalytics = v);
                        updateSetting('anonymousAnalytics', v);
                      },
                    ),
                    _divider(),
                    _staticRow("Data storage", "Local device"),
                    _divider(),
                    _actionRow(
                      title: "Clear local data",
                      subtitle: "Delete check-ins and focus sessions",
                      icon: Icons.delete_outline_rounded,
                      onTap: clearLocalData,
                      destructive: true,
                    ),
                  ],
                ),
              ),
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
            child: Icon(Icons.arrow_back_rounded, color: SettingsScreen.dark),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          "Settings",
          style: GoogleFonts.plusJakartaSans(
            color: SettingsScreen.dark,
            fontSize: 30,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          color: SettingsScreen.grey,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
      child: child,
    );
  }

  Widget _switchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    color: SettingsScreen.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: SettingsScreen.green,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _staticRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: SettingsScreen.grey,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: SettingsScreen.grey),
        ],
      ),
    );
  }

  Widget _actionRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final color = destructive ? const Color(0xFFE57373) : SettingsScreen.green;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      color: SettingsScreen.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }

  Widget _numberRow({
    required String title,
    required int value,
    required String suffix,
    required int min,
    required int max,
    required int step,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900),
            ),
          ),
          _stepButton(
            icon: Icons.remove_rounded,
            onTap: value <= min ? null : () => onChanged(value - step),
          ),
          SizedBox(
            width: 74,
            child: Text(
              "$value $suffix",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: SettingsScreen.dark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _stepButton(
            icon: Icons.add_rounded,
            onTap: value >= max ? null : () => onChanged(value + step),
          ),
        ],
      ),
    );
  }

  Widget _stepButton({required IconData icon, required VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: onTap == null
              ? const Color(0xFFECEDE8)
              : SettingsScreen.green.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
          color: onTap == null ? SettingsScreen.grey : SettingsScreen.green,
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(height: 1, color: const Color(0xFFECEDE8));
  }
}
