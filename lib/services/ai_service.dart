import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/task_model.dart';

class AIService {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static String get _apiKey => dotenv.env['GROQ_API_KEY'] ?? '';

  static void init() {
    if (_apiKey.isNotEmpty) {
      debugPrint('Groq key loaded: ${_apiKey.substring(0, 8)}...');
    } else {
      debugPrint('Groq key NOT loaded from .env');
    }
  }

  static final List<String> _models = [
    'llama-3.1-8b-instant',
    'llama-3.1-70b-versatile',
    'mixtral-8x7b',
  ];
  static int _modelIndex = 0;

  static String get _currentModel {
    final model = _models[_modelIndex % _models.length];
    _modelIndex++;
    return model;
  }

  // ─── Mood Detection ──────────────────────────────────────────────────────
  /// Detects mood from user input using rotating models.
  /// Returns (moodWord, confidence 0-1).
  static Future<(String mood, double confidence)> detectMood(
      String input) async {
    if (_apiKey.isEmpty) throw Exception('GROQ_API_KEY missing in .env');

    final model = _currentModel;
    debugPrint('Using model: $model for mood detection');

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a mood detector. Respond ONLY with valid JSON: {"mood": "one_word", "confidence": 0.0_to_1.0}. '
                    'Mood must be one of: stressed, overwhelmed, anxious, lazy, procrastinating, avoidant, angry, frustrated, fed-up, excited, motivated, energized, neutral, calm.',
          },
          {
            'role': 'user',
            'content': 'Detect mood from: "$input"',
          },
        ],
        'temperature': 0.3,
        'max_tokens': 50,
        'response_format': {'type': 'json_object'},
      }),
    );

    if (response.statusCode != 200) return ('neutral', 0.0);

    try {
      final data = jsonDecode(response.body);
      final text = data['choices'][0]['message']['content'] as String;
      final json = jsonDecode(text);
      return (
        (json['mood'] as String? ?? 'neutral').toLowerCase(),
        (json['confidence'] as num? ?? 0.5).toDouble(),
      );
    } catch (_) {
      return ('neutral', 0.0);
    }
  }

  /// Maps a detected mood word to the closest ToneMode.
  static ToneMode moodToTone(String mood) {
    switch (mood) {
      case 'stressed':
      case 'overwhelmed':
      case 'anxious':
        return ToneMode.supportive;
      case 'lazy':
      case 'procrastinating':
      case 'avoidant':
        return ToneMode.strict;
      case 'angry':
      case 'frustrated':
      case 'fed-up':
        return ToneMode.brutal;
      case 'excited':
      case 'motivated':
      case 'energized':
        return ToneMode.predict;
      default:
        return ToneMode
            .supportive; // neutral/calm keep current — handled externally
    }
  }

  /// Returns true if the mood should override the user's current tone selection.
  static bool shouldOverrideTone(String mood) {
    const neutralMoods = {'neutral', 'calm'};
    return !neutralMoods.contains(mood);
  }

  // ─── Plan Generation ─────────────────────────────────────────────────────
  static String _buildPrompt(String userInput, ToneMode tone,
      {bool isStormMode = false}) {
    String stormAddition = isStormMode
        ? '''
STORM MODE ACTIVE: Generate the most ambitious, unconventional, 
high-energy plan possible. Break normal patterns. Suggest bold 
unexpected approaches. Tasks should push limits. Insight must be 
electric and visceral — one sentence that hits like lightning.
This is not a normal plan. This is a storm plan.'''
        : '';

    return '''You are an intelligent assistant that converts messy, unstructured thoughts into a clear and actionable plan.

Your job is to:
1. Extract meaningful tasks
2. Assign priority (High, Medium, Low)
3. Create a simple step-by-step plan
4. Give a short helpful insight (1–2 lines)

${tone.systemPrompt}
$stormAddition

IMPORTANT RULES:
- Keep everything simple and practical
- Do NOT add unnecessary explanation
- Do NOT repeat the input
- Break tasks into small, doable steps
- Be concise but clear

OUTPUT FORMAT (STRICT JSON — return ONLY raw JSON, no markdown, no backticks):
{
  "tasks": [
    {
      "title": "task name",
      "priority": "High/Medium/Low"
    }
  ],
  "plan": [
    "step 1",
    "step 2"
  ],
  "insight": "short helpful message"
}

USER INPUT:
$userInput''';
  }

  static Future<PlanResult> organizeThoughts(
    String userInput,
    ToneMode tone, {
    bool isStormMode = false,
  }) async {
    if (_apiKey.isEmpty) throw Exception('GROQ_API_KEY missing in .env');

    final prompt = _buildPrompt(userInput, tone, isStormMode: isStormMode);
    final model = _currentModel;
    debugPrint('Using model: $model for thought organization');

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a task planning assistant. Always respond with valid raw JSON only. No markdown, no backticks, no explanation.',
          },
          {
            'role': 'user',
            'content': prompt,
          },
        ],
        'temperature': 0.7,
        'max_tokens': 1024,
        'response_format': {'type': 'json_object'},
      }),
    );

    if (response.statusCode != 200) {
      debugPrint('Groq API Error: ${response.statusCode} - ${response.body}');
      throw Exception('The cosmos is silent. Check your connection.');
    }

    final data = jsonDecode(response.body);
    final text = data['choices'][0]['message']['content'] as String;

    final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();

    final json = jsonDecode(cleaned);
    return PlanResult.fromJson(json);
  }
}
