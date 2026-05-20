import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/journal_entry.dart';

class StorageService {
  static const _entriesKey = 'journal_entries';

  Future<List<JournalEntry>> loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_entriesKey);
      if (raw == null) return [];
      final List<dynamic> list = json.decode(raw) as List;
      return list
          .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEntry(JournalEntry entry) async {
    final entries = await loadEntries();
    final idx = entries.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      entries[idx] = entry;
    } else {
      entries.add(entry);
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _entriesKey, json.encode(entries.map((e) => e.toJson()).toList()));
  }

  Future<void> deleteEntry(String id) async {
    final entries = await loadEntries();
    entries.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _entriesKey, json.encode(entries.map((e) => e.toJson()).toList()));
  }

  /// Returns the mood art directory path on mobile, null on web.
  Future<String?> getMoodImagesDirectory() async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final moodDir = Directory('${dir.path}/mood_art');
      if (!await moodDir.exists()) await moodDir.create(recursive: true);
      return moodDir.path;
    } catch (_) {
      return null;
    }
  }
}
