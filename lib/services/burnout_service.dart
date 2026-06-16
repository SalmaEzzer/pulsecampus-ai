import 'analytics_service.dart';

class BurnoutService {
  final AnalyticsService analytics = AnalyticsService();

  int burnoutScore() {
    final stress = analytics.averageStress();
    final energy = analytics.averageEnergy();
    final focusMinutes = analytics.totalFocusMinutes();

    double score = 0;

    score += stress * 0.5;

    score += (100 - energy) * 0.3;

    if (focusMinutes < 60) {
      score += 20;
    } else if (focusMinutes < 180) {
      score += 10;
    }

    return score.clamp(0, 100).round();
  }

  String burnoutRisk() {
    final score = burnoutScore();

    if (score >= 75) {
      return "High";
    }

    if (score >= 50) {
      return "Medium";
    }

    return "Low";
  }

  String recommendation() {
    final score = burnoutScore();

    if (score >= 75) {
      return "Your burnout risk is high. Reduce workload and prioritize recovery.";
    }

    if (score >= 50) {
      return "Your stress is increasing. Balance focus sessions with breaks.";
    }

    return "Your wellbeing indicators look stable. Keep your current routine.";
  }
}
