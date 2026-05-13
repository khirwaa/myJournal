class LifeAreaEntry {
  final String areaId;
  double score; // 1–10
  String text;

  LifeAreaEntry({
    required this.areaId,
    this.score = 5.0,
    this.text = '',
  });

  Map<String, dynamic> toJson() => {
        'areaId': areaId,
        'score': score,
        'text': text,
      };

  factory LifeAreaEntry.fromJson(Map<String, dynamic> json) => LifeAreaEntry(
        areaId: json['areaId'] as String,
        score: (json['score'] as num).toDouble(),
        text: json['text'] as String,
      );
}
