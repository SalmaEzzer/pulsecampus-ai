import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  Future<String?> _userId() async {
    try {
      var user = _client.auth.currentUser;
      user ??= (await _client.auth.signInAnonymously()).user;
      return user?.id;
    } catch (_) {
      return null;
    }
  }

  Future<void> syncMoodCheckIn(Map<String, dynamic> item) async {
    final userId = await _userId();
    if (userId == null) return;

    try {
      await _client.from('mood_checkins').insert({
        'user_id': userId,
        'checked_at': item['date'],
        'mood': item['mood'],
        'emoji': item['emoji'],
        'energy': item['energy'],
        'stress': item['stress'],
        'journal': item['journal'],
      });
    } catch (_) {
      // Local Hive storage remains the source of truth if sync is unavailable.
    }
  }

  Future<void> syncFocusSession(Map<String, dynamic> item) async {
    final userId = await _userId();
    if (userId == null) return;

    try {
      await _client.from('focus_sessions').insert({
        'user_id': userId,
        'started_at': item['startedAt'],
        'finished_at': item['finishedAt'],
        'minutes': item['minutes'],
        'type': item['type'],
        'completed': item['completed'],
      });
    } catch (_) {
      // Focus sessions are still saved locally when cloud sync fails.
    }
  }

  Future<void> saveAiResult({
    required String type,
    required String content,
  }) async {
    final userId = await _userId();
    if (userId == null) return;

    try {
      await _client.from('ai_results').insert({
        'user_id': userId,
        'type': type,
        'content': content,
      });
    } catch (_) {
      // AI responses stay available from Hive even without network sync.
    }
  }

  Future<String?> generateGeminiCoach({
    required String type,
    required String moodSummary,
    required String focusSummary,
    required int burnoutScore,
    required String burnoutRisk,
  }) async {
    final userId = await _userId();
    if (userId == null) return null;

    try {
      final response = await _client.functions.invoke(
        'gemini-coach',
        body: {
          'type': type,
          'moodSummary': moodSummary,
          'focusSummary': focusSummary,
          'burnoutScore': burnoutScore,
          'burnoutRisk': burnoutRisk,
        },
      );

      final data = response.data;
      if (data is Map && data['content'] is String) {
        final content = data['content'].toString().trim();
        return content.isEmpty ? null : content;
      }
    } catch (_) {
      return null;
    }

    return null;
  }
}
