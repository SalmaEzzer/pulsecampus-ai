import 'analytics_service.dart';

class StreakService {
  final AnalyticsService analytics = AnalyticsService();

  String _dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Set<String> activeDays() {
    final days = <String>{};

    for (final item in analytics.moodEntries()) {
      final rawDate = item['date']?.toString();
      if (rawDate == null) continue;

      final date = DateTime.tryParse(rawDate);
      if (date == null) continue;

      days.add(_dateKey(date));
    }

    for (final item in analytics.focusEntries()) {
      final rawDate = item['date']?.toString();
      if (rawDate == null) continue;

      final date = DateTime.tryParse(rawDate);
      if (date == null) continue;

      days.add(_dateKey(date));
    }

    return days;
  }

  int currentStreak() {
    final days = activeDays();
    if (days.isEmpty) return 0;

    int streak = 0;
    DateTime day = DateTime.now();

    for (int i = 0; i < 365; i++) {
      if (days.contains(_dateKey(day))) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  int longestStreak() {
    final days = activeDays().toList()..sort();
    if (days.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    for (int i = 1; i < days.length; i++) {
      final previous = DateTime.parse(days[i - 1]);
      final currentDay = DateTime.parse(days[i]);

      final diff = currentDay.difference(previous).inDays;

      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else if (diff > 1) {
        current = 1;
      }
    }

    return longest;
  }

  bool isActiveToday() {
    return activeDays().contains(_dateKey(DateTime.now()));
  }
}
