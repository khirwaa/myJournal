import 'dart:math';
import '../core/constants.dart';

// TFLite import — uncomment and configure once you add a model file to assets/models/
// import 'package:tflite_flutter/tflite_flutter.dart';

class AiService {
  // ignore: unused_field
  static const _modelPath = 'assets/models/journal_model.tflite';
  final _rng = Random();

  // ignore: unused_field
  final bool _modelLoaded = false;

  // Interpreter? _interpreter;

  Future<void> initialize() async {
    // Uncomment below once you place a TFLite model at assets/models/journal_model.tflite
    // try {
    //   _interpreter = await Interpreter.fromAsset(_modelPath);
    //   _modelLoaded = true;
    // } catch (e) {
    //   _modelLoaded = false;
    // }
  }

  /// Returns a journaling prompt for the given life area.
  /// Uses the TFLite model when available, falls back to curated prompts.
  String getOpeningPrompt(String areaId, {String existingText = ''}) {
    // When TFLite model is loaded, run inference here instead.
    // if (_modelLoaded) return _runInference(areaId, existingText);
    return _curatedPrompt(areaId, existingText);
  }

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

  void dispose() {
    // _interpreter?.close();
  }
}
