import 'package:hive/hive.dart';

class AnalyticsService {
  final Box moodBox = Hive.box('moodBox');
  final Box focusBox = Hive.box('focusBox');

  List<Map<String, dynamic>> moodEntries() {
    return moodBox.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  List<Map<String, dynamic>> focusEntries() {
    return focusBox.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  int totalCheckins() => moodBox.length;

  int totalFocusSessions() => focusBox.length;

  int totalFocusMinutes() {
    int total = 0;

    for (final entry in focusEntries()) {
      total += int.tryParse(entry['minutes'].toString()) ?? 0;
    }

    return total;
  }

  int averageEnergy() {
    final entries = moodEntries();
    if (entries.isEmpty) return 0;

    final total = entries.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['energy'].toString()) ?? 0),
    );

    return (total / entries.length).round();
  }

  int averageStress() {
    final entries = moodEntries();
    if (entries.isEmpty) return 0;

    final total = entries.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['stress'].toString()) ?? 0),
    );

    return (total / entries.length).round();
  }

  String mostCommonMood() {
    final entries = moodEntries();
    if (entries.isEmpty) return "No data";

    final counts = <String, int>{};

    for (final item in entries) {
      final mood = item['mood']?.toString() ?? "Unknown";
      counts[mood] = (counts[mood] ?? 0) + 1;
    }

    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  Map<String, int> moodFrequency() {
    final counts = <String, int>{};

    for (final item in moodEntries()) {
      final mood = item['mood']?.toString() ?? "Unknown";
      counts[mood] = (counts[mood] ?? 0) + 1;
    }

    return counts;
  }

  List<Map<String, dynamic>> lastMoods(int limit) {
    return moodEntries().reversed.take(limit).toList();
  }

  List<Map<String, dynamic>> lastMoodsChronological(int limit) {
    return lastMoods(limit).reversed.toList();
  }

  List<Map<String, dynamic>> lastFocusSessions(int limit) {
    return focusEntries().reversed.take(limit).toList();
  }

  Map<String, int> focusMinutesByDate() {
    final result = <String, int>{};

    for (final item in focusEntries()) {
      final rawDate = item['date']?.toString();
      if (rawDate == null) continue;

      final date = DateTime.tryParse(rawDate);
      if (date == null) continue;

      final key =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final minutes = int.tryParse(item['minutes'].toString()) ?? 0;

      result[key] = (result[key] ?? 0) + minutes;
    }

    return result;
  }

  int averageEnergyFor(List<Map<String, dynamic>> entries) {
    if (entries.isEmpty) return 0;

    final total = entries.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['energy'].toString()) ?? 0),
    );

    return (total / entries.length).round();
  }

  int averageStressFor(List<Map<String, dynamic>> entries) {
    if (entries.isEmpty) return 0;

    final total = entries.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['stress'].toString()) ?? 0),
    );

    return (total / entries.length).round();
  }
}
