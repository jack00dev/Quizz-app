class ThemeModel {
  final String id;
  final String phaseId;
  final String title;
  final String difficulty;
  bool isLocked;       // nouveau champ
  int? userScore;      // score obtenu par l'utilisateur

  ThemeModel({
    required this.id,
    required this.phaseId,
    required this.title,
    this.difficulty = 'facile',
    this.isLocked = false,
    this.userScore,
  });

  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    return ThemeModel(
      id: json['id']!.toString(),
      phaseId: json['phase_id']?.toString() ?? '',
      title: json['title'] ?? '',
      difficulty: json['difficulty'] ?? 'facile',
      isLocked: json['is_locked'] ?? false,
      userScore: json['user_score'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phase_id': phaseId,
      'title': title,
      'difficulty': difficulty,
      'is_locked': isLocked,
      'user_score': userScore,
    };
  }
}
