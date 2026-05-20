import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/constants.dart';
import '../models/journal_entry.dart';
import '../models/life_area.dart';
import '../services/ai_service.dart';
import '../services/image_generator_service.dart';
import '../services/storage_service.dart';

class JournalProvider extends ChangeNotifier {
  final StorageService _storage;
  final AiService _ai;
  final ImageGeneratorService _imageGen;

  JournalProvider(this._storage, this._ai, this._imageGen);

  List<JournalEntry> _entries = [];
  JournalEntry? _currentEntry;
  int _currentAreaIndex = 0;
  bool _loading = false;
  bool _saving = false;

  List<JournalEntry> get entries => _entries;
  JournalEntry? get currentEntry => _currentEntry;
  int get currentAreaIndex => _currentAreaIndex;
  bool get loading => _loading;
  bool get saving => _saving;
  bool get modelReady => _ai.modelReady;

  int _modelDownloadProgress = 0;
  bool _modelDownloading = false;
  int get modelDownloadProgress => _modelDownloadProgress;
  bool get modelDownloading => _modelDownloading;

  bool get hasTodayEntry {
    final today = DateTime.now();
    return _entries.any((e) =>
        e.date.year == today.year &&
        e.date.month == today.month &&
        e.date.day == today.day);
  }

  JournalEntry? get todayEntry {
    final today = DateTime.now();
    try {
      return _entries.firstWhere((e) =>
          e.date.year == today.year &&
          e.date.month == today.month &&
          e.date.day == today.day);
    } catch (_) {
      return null;
    }
  }

  Future<void> initAi() async {
    await _ai.initialize();
    notifyListeners();
  }

  Future<void> downloadAiModel(String url) async {
    _modelDownloading = true;
    _modelDownloadProgress = 0;
    notifyListeners();
    try {
      await _ai.downloadModel(
        url: url,
        onProgress: (p) {
          _modelDownloadProgress = p;
          notifyListeners();
        },
      );
    } finally {
      _modelDownloading = false;
      notifyListeners();
    }
  }

  Future<String> getOpeningPromptAsync() async {
    if (_currentEntry == null) return '';
    final areaId = kLifeAreas[_currentAreaIndex].id;
    final text = _currentEntry!.areas[_currentAreaIndex].text;
    return _ai.getOpeningPromptAsync(areaId, existingText: text);
  }

  Future<String> generateInsightsAsync(List<LifeAreaEntry> areas) =>
      _ai.generateInsightsAsync(areas);

  Future<void> loadEntries() async {
    _loading = true;
    notifyListeners();
    _entries = await _storage.loadEntries();
    _loading = false;
    notifyListeners();
  }

  void startJournal() {
    _currentEntry = JournalEntry(
      id: const Uuid().v4(),
      date: DateTime.now(),
      areas: kLifeAreas
          .map((a) => LifeAreaEntry(areaId: a.id))
          .toList(),
    );
    _currentAreaIndex = 0;
    notifyListeners();
  }

  void updateCurrentArea({double? score, String? text}) {
    if (_currentEntry == null) return;
    final area = _currentEntry!.areas[_currentAreaIndex];
    if (score != null) area.score = score;
    if (text != null) area.text = text;
    notifyListeners();
  }

  bool get canGoNext => _currentAreaIndex < kLifeAreas.length - 1;
  bool get canGoBack => _currentAreaIndex > 0;

  void nextArea() {
    if (canGoNext) {
      _currentAreaIndex++;
      notifyListeners();
    }
  }

  void prevArea() {
    if (canGoBack) {
      _currentAreaIndex--;
      notifyListeners();
    }
  }

  String getPrompt() {
    if (_currentEntry == null) return '';
    final areaId = kLifeAreas[_currentAreaIndex].id;
    final currentText = _currentEntry!.areas[_currentAreaIndex].text;
    return _ai.getOpeningPrompt(areaId, existingText: currentText);
  }

  String getFollowUp() {
    if (_currentEntry == null) return '';
    final areaId = kLifeAreas[_currentAreaIndex].id;
    final currentText = _currentEntry!.areas[_currentAreaIndex].text;
    return _ai.getFollowUpPrompt(areaId, currentText);
  }

  Future<JournalEntry?> finishJournal() async {
    if (_currentEntry == null) return null;
    _saving = true;
    notifyListeners();

    try {
      try {
        final imagePath = await _imageGen.generateMoodArt(
          _currentEntry!.id,
          _currentEntry!.areas,
          _currentEntry!.date,
        );
        _currentEntry!.moodImagePath = imagePath;
      } catch (_) {
        // Image generation failed — entry still saves; SummaryScreen falls back to live painter
      }
      await _storage.saveEntry(_currentEntry!);
      await loadEntries();
      final saved = _currentEntry;
      _currentEntry = null;
      _saving = false;
      notifyListeners();
      return saved;
    } catch (e) {
      _saving = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> seedSampleEntry() async {
    _saving = true;
    notifyListeners();

    final entry = JournalEntry(
      id: const Uuid().v4(),
      date: DateTime.now(),
      areas: [
        LifeAreaEntry(
          areaId: 'health',
          score: 5.5,
          text:
              'I feel a little sluggish today. I am planning to go play tennis in the evening. I should stretch a little. I was smoking yesterday, and I would like to quit.',
        ),
        LifeAreaEntry(
          areaId: 'career',
          score: 7.0,
          text:
              'I have been doing well. Taking a look at my investments and thinking on secondary investment opportunities.',
        ),
        LifeAreaEntry(
          areaId: 'relationships',
          score: 6.0,
          text:
              'I have been building a better bond with my family. My relationship with my colleagues have improved as well. My priority has been to find a partner for myself, but I am still struggling with it.',
        ),
        LifeAreaEntry(
          areaId: 'growth',
          score: 5.0,
          text: 'Taking time to reflect and explore new perspectives.',
        ),
        LifeAreaEntry(
          areaId: 'fun',
          score: 4.0,
          text: 'I was listening to music today.',
        ),
        LifeAreaEntry(
          areaId: 'environment',
          score: 6.5,
          text: 'I enjoy a calm environment.',
        ),
      ],
    );

    try {
      final imagePath =
          await _imageGen.generateMoodArt(entry.id, entry.areas, entry.date);
      entry.moodImagePath = imagePath;
    } catch (_) {}

    await _storage.saveEntry(entry);
    await loadEntries();
    _saving = false;
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    await _storage.deleteEntry(id);
    await loadEntries();
  }

  void cancelJournal() {
    _currentEntry = null;
    _currentAreaIndex = 0;
    notifyListeners();
  }
}
