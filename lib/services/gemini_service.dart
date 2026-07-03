import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/gemini_config.dart';
import 'supabase_service.dart';

class GeminiService {
  GeminiService()
    : model = GenerativeModel(
        model: GeminiConfig.model,
        apiKey: GeminiConfig.apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.55,
          topP: 0.9,
          topK: 40,
          maxOutputTokens: 700,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
          SafetySetting(
            HarmCategory.sexuallyExplicit,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.dangerousContent,
            HarmBlockThreshold.medium,
          ),
        ],
        systemInstruction: Content.system('''
You are PulseCampus AI, a student wellbeing and productivity coach.
Be practical, concise, warm, and non-clinical.
Never diagnose medical conditions.
Encourage professional or campus support when the student data suggests serious distress.
'''),
      );

  final GenerativeModel model;

  Future<String> _generateText({
    required String prompt,
    required String fallback,
    bool requireCompleteSentence = false,
  }) async {
    if (!GeminiConfig.isConfigured) {
      return "Gemini is not configured yet. Add GEMINI_API_KEY with --dart-define to enable live AI coaching.";
    }

    try {
      final tokenCount = await model.countTokens([Content.text(prompt)]);
      final response = await model.generateContent([
        Content.text('''
Token budget note: this request has about ${tokenCount.totalTokens} input tokens.

$prompt
'''),
      ]);

      final text = response.text?.trim();
      if (text == null || text.isEmpty) return fallback;
      if (requireCompleteSentence && !_looksComplete(text)) return fallback;
      return text;
    } catch (_) {
      return fallback;
    }
  }

  bool _looksComplete(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return false;

    final lower = cleaned.toLowerCase();
    const unfinishedEndings = [
      ' but',
      ' but there',
      ' but there are',
      ' and',
      ' or',
      ' because',
      ' while',
      ' with',
      ' to',
      ' for',
      ' are',
      ' is',
      ' mostly',
      ' your',
      ' a',
      ' the',
      ' there are',
    ];

    if (unfinishedEndings.any(lower.endsWith)) return false;
    return RegExp(r'[.!?]"?$').hasMatch(cleaned);
  }

  Future<String> generateFullInsight({
    required String moodSummary,
    required String focusSummary,
    required int burnoutScore,
    required String burnoutRisk,
  }) async {
    final fallback = _localInsightFallback(
      burnoutScore: burnoutScore,
      burnoutRisk: burnoutRisk,
    );

    final cloudResponse = await SupabaseService.instance.generateGeminiCoach(
      type: 'personal_recommendation',
      moodSummary: moodSummary,
      focusSummary: focusSummary,
      burnoutScore: burnoutScore,
      burnoutRisk: burnoutRisk,
    );
    if (cloudResponse != null && _looksComplete(cloudResponse)) {
      return cloudResponse;
    }

    final prompt =
        '''
Mood data:
$moodSummary

Focus data:
$focusSummary

Burnout score:
$burnoutScore/100

Burnout risk:
$burnoutRisk

Generate a personalized recommendation for the student.

Rules:
- Use 2 complete sentences.
- Maximum 45 words total.
- Be practical and supportive.
- Mention study focus, rest, stress, or energy.
- Do not give medical diagnosis.
- Do not say you are an AI.
- Do not end with an unfinished clause.
- Return only the recommendation.
''';

    return _generateText(
      prompt: prompt,
      fallback: fallback,
      requireCompleteSentence: true,
    );
  }

  Future<String> generateWeeklyReport({
    required String moodSummary,
    required String focusSummary,
    required int burnoutScore,
    required String burnoutRisk,
  }) async {
    final fallback = _localWeeklyFallback(
      burnoutScore: burnoutScore,
      burnoutRisk: burnoutRisk,
    );

    final cloudResponse = await SupabaseService.instance.generateGeminiCoach(
      type: 'weekly_report',
      moodSummary: moodSummary,
      focusSummary: focusSummary,
      burnoutScore: burnoutScore,
      burnoutRisk: burnoutRisk,
    );
    if (cloudResponse != null && _looksComplete(cloudResponse)) {
      return cloudResponse;
    }

    final prompt =
        '''
Create a weekly student wellbeing report.

Mood data:
$moodSummary

Focus data:
$focusSummary

Burnout score:
$burnoutScore/100

Burnout risk:
$burnoutRisk

Rules:
- Use exactly 4 short bullet points.
- Each bullet must be one complete sentence.
- Maximum 12 words per bullet.
- Mention energy trend, stress trend, focus activity, and one recommendation.
- No medical diagnosis.
- Do not say you are an AI.
- Do not write an introduction.
- Do not end with an unfinished clause.
''';

    return _generateText(
      prompt: prompt,
      fallback: fallback,
      requireCompleteSentence: true,
    );
  }

  Future<String> generateDailyPlan({
    required String moodSummary,
    required String focusSummary,
    required int burnoutScore,
    required String burnoutRisk,
  }) async {
    final fallback = _localDailyPlanFallback(burnoutRisk: burnoutRisk);

    final cloudResponse = await SupabaseService.instance.generateGeminiCoach(
      type: 'daily_plan',
      moodSummary: moodSummary,
      focusSummary: focusSummary,
      burnoutScore: burnoutScore,
      burnoutRisk: burnoutRisk,
    );
    if (cloudResponse != null && _looksComplete(cloudResponse)) {
      return cloudResponse;
    }

    final prompt =
        '''
Create a realistic study day plan for a university student.

Mood data:
$moodSummary

Focus data:
$focusSummary

Burnout score:
$burnoutScore/100

Burnout risk:
$burnoutRisk

Rules:
- Return exactly 4 short lines.
- Each line must be a complete sentence.
- Each line starts with a time block or priority label.
- Include one recovery break.
- Include one focus session suggestion.
- Keep the tone calm and professional.
- No medical diagnosis.
- Do not write an introduction.
- Do not end with an unfinished clause.
''';

    return _generateText(
      prompt: prompt,
      fallback: fallback,
      requireCompleteSentence: true,
    );
  }

  String _localInsightFallback({
    required int burnoutScore,
    required String burnoutRisk,
  }) {
    if (burnoutRisk == "High" || burnoutScore >= 75) {
      return "Keep today light and protect recovery time. Choose one essential task, then take a real break before more focus work.";
    }

    if (burnoutRisk == "Medium" || burnoutScore >= 50) {
      return "Your workload may need balance today. Do one focused session, then add a short reset before continuing.";
    }

    return "Your wellbeing indicators look stable today. Use this energy for one meaningful focus session, then pause before switching tasks.";
  }

  String _localDailyPlanFallback({required String burnoutRisk}) {
    if (burnoutRisk == "High") {
      return "Priority 1: Handle only the most urgent task.\nFocus: Use one short 20-minute session.\nBreak: Take a longer recovery pause.\nWrap-up: Stop after one clear win.";
    }

    return "Priority 1: Choose one important task.\nFocus: Do one 25-minute session.\nBreak: Take 5 minutes away from the screen.\nWrap-up: Note one win from today.";
  }

  String _localWeeklyFallback({
    required int burnoutScore,
    required String burnoutRisk,
  }) {
    return "- Energy patterns are being tracked from check-ins.\n- Burnout risk is currently $burnoutRisk at $burnoutScore/100.\n- Focus progress updates after completed sessions.\n- Keep one realistic study goal for tomorrow.";
  }
}
