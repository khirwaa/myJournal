import 'dart:math';
import 'package:flutter_gemma/flutter_gemma.dart';
import '../core/constants.dart';
import '../models/life_area.dart';

class AiService {
  final _rng = Random();
  InferenceModel? _model;

  bool get modelReady => _model != null;

  /// Tries to load an already-downloaded model. Safe to call on startup.
  Future<void> initialize() async {
    try {
      _model = await FlutterGemma.getActiveModel(maxTokens: 512);
    } catch (_) {
      // No model on device yet — falls back to curated prompts
    }
  }

  /// Downloads a model from [url] and loads it.
  ///
  /// Get the URL from HuggingFace after accepting the Gemma licence:
  ///   https://huggingface.co/google/gemma-3-270m-it-litert-preview
  /// Recommended file: gemma-3-270m-it-int4.task  (~300 MB)
  Future<void> downloadModel({
    required String url,
    void Function(int progress)? onProgress,
  }) async {
    await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
        .fromNetwork(url)
        .withProgress((p) => onProgress?.call(p))
        .install();
    _model = await FlutterGemma.getActiveModel(maxTokens: 512);
  }

  // ── Prompts ──────────────────────────────────────────────────────────────

  /// Async version: uses Gemma when available, otherwise returns a curated prompt.
  Future<String> getOpeningPromptAsync(
    String areaId, {
    String existingText = '',
  }) async {
    if (_model != null) {
      try {
        final config = kLifeAreas.firstWhere((a) => a.id == areaId);
        final chat = await _model!.createChat();
        final prompt = existingText.trim().isEmpty
            ? 'Give me one short, warm journaling question about ${config.name}. '
                'One sentence only, end with a question mark.'
            : 'I\'ve written about ${config.name}: "$existingText". '
                'Give me a thoughtful follow-up question. One sentence only.';
        await chat.addQueryChunk(Message(text: prompt, isUser: true));
        final response = await chat.generateChatResponse();
        if (response is TextResponse) {
          final text = response.token.trim();
          if (text.isNotEmpty) return text;
        }
      } catch (_) {}
    }
    return _curatedPrompt(areaId, existingText);
  }

  /// Sync version — always returns a curated prompt immediately.
  String getOpeningPrompt(String areaId, {String existingText = ''}) =>
      _curatedPrompt(areaId, existingText);

  String getFollowUpPrompt(String areaId, String existingText) {
    if (existingText.trim().isEmpty) return getOpeningPrompt(areaId);
    final config = kLifeAreas.firstWhere((a) => a.id == areaId);
    return config.followUpPrompts[_rng.nextInt(config.followUpPrompts.length)];
  }

  String _curatedPrompt(String areaId, String existingText) {
    final config = kLifeAreas.firstWhere((a) => a.id == areaId);
    final prompts = existingText.trim().isEmpty
        ? config.openingPrompts
        : config.followUpPrompts;
    return prompts[_rng.nextInt(prompts.length)];
  }

  // ── Insights ─────────────────────────────────────────────────────────────

  /// Async version: uses Gemma when available, otherwise falls back to rule-based.
  Future<String> generateInsightsAsync(List<LifeAreaEntry> areas) async {
    if (_model != null) {
      try {
        final chat = await _model!.createChat();
        final summary = areas.map((a) {
          final cfg = kLifeAreas.firstWhere((c) => c.id == a.areaId);
          final note =
              a.text.isNotEmpty ? ' — ${a.text}' : '';
          return '${cfg.name}: ${a.score.toStringAsFixed(1)}/10$note';
        }).join('\n');
        await chat.addQueryChunk(Message(
          text: 'Based on this journal entry, write 3–4 sentences of warm, '
              'personal insights. Mention the strongest area, one that needs '
              'care, and one gentle actionable suggestion:\n\n$summary',
          isUser: true,
        ));
        final response = await chat.generateChatResponse();
        if (response is TextResponse) {
          final text = response.token.trim();
          if (text.isNotEmpty) return text;
        }
      } catch (_) {}
    }
    return generateInsights(areas);
  }

  /// Sync rule-based insights — used as the fallback.
  String generateInsights(List<LifeAreaEntry> areas) {
    if (areas.isEmpty) return '';

    double totalScore = 0;
    for (final a in areas) {
      totalScore += a.score;
    }
    final avg = totalScore / areas.length;

    final sorted = [...areas]..sort((a, b) => b.score.compareTo(a.score));
    final best = sorted.first;
    final worst = sorted.last;

    final bestConfig = kLifeAreas.firstWhere((c) => c.id == best.areaId);
    final worstConfig = kLifeAreas.firstWhere((c) => c.id == worst.areaId);

    final buf = StringBuffer();

    if (avg >= 7.5) {
      buf.writeln(
          'Your energy and balance are strong today — keep riding this momentum.');
    } else if (avg >= 5.5) {
      buf.writeln(
          'A balanced day with room to grow. Some areas are shining while others need a little attention.');
    } else {
      buf.writeln(
          'Today feels challenging. Being aware of that is already a step forward — be gentle with yourself.');
    }

    buf.writeln(
        '\nStrongest area: ${bestConfig.name} (${best.score.toStringAsFixed(1)}/10).');

    if (worst.score < 5.5) {
      buf.writeln(
          'Needs attention: ${worstConfig.name} (${worst.score.toStringAsFixed(1)}/10) — even a small action here can shift things.');
    }

    for (final a in areas) {
      final t = a.text.toLowerCase();
      if (t.contains('smok') || t.contains('quit')) {
        buf.writeln(
            '\nYou mentioned wanting to quit smoking. Naming it is the first step — consider picking one small trigger to avoid tomorrow.');
      }
      if (t.contains('partner') || t.contains('lonely') ||
          (t.contains('struggling') && a.areaId == 'relationships')) {
        buf.writeln(
            '\nFinding connection takes time and courage. Is there one person you could reach out to this week?');
      }
      if (t.contains('invest') || t.contains('financial') ||
          t.contains('secondary')) {
        buf.writeln(
            '\nYour financial awareness is a real strength — staying intentional about investments keeps long-term goals on track.');
      }
    }

    return buf.toString().trim();
  }

  void dispose() {}
}
