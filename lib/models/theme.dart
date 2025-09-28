class ThemeModel {
  final String id;
  final String phaseId;
  final String title;
  final String difficulty;

  ThemeModel({
    required this.id,
    required this.phaseId,
    required this.title,
    this.difficulty = 'facile',
  });

  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    return ThemeModel(
      id: json['id']!.toString(),
      phaseId: json['phase_id']?.toString() ?? '',
      title: json['title'] ?? '',
      difficulty: json['difficulty'] ?? 'facile',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phase_id': phaseId,
      'title': title,
      'difficulty': difficulty,
    };
  }
}