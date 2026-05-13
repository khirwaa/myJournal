import 'life_area.dart';

class JournalEntry {
  final String id;
  final DateTime date;
  final List<LifeAreaEntry> areas;
  String? moodImagePath;

  JournalEntry({
    required this.id,
    required this.date,
    required this.areas,
    this.moodImagePath,
  });

  double get averageScore {
    if (areas.isEmpty) return 0;
    return areas.map((a) => a.score).reduce((a, b) => a + b) / areas.length;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'areas': areas.map((a) => a.toJson()).toList(),
        'moodImagePath': moodImagePath,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        areas: (json['areas'] as List)
            .map((a) => LifeAreaEntry.fromJson(a as Map<String, dynamic>))
            .toList(),
        moodImagePath: json['moodImagePath'] as String?,
      );
}
