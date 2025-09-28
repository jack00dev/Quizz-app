class QuestionModel {
  final String? id;
  final String themeId;
  final String content;
  final int points;
  final List<String> options;
  final List<int> correctAnswers; // index des bonnes réponses

  QuestionModel({
    this.id,
    required this.themeId,
    required this.content,
    this.points = 0,
    required this.options,
    required this.correctAnswers,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id']?.toString(),
      themeId: json['theme_id']?.toString() ?? '',
      content: json['content'] ?? '',
      points: int.tryParse(json['points']?.toString() ?? '') ?? 0,
      options: List<String>.from(json['options'] ?? []),
      correctAnswers: List<int>.from(json['correct_answers'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'theme_id': themeId,
      'content': content,
      'points': points,
      'options': options,
      'correct_answers': correctAnswers,
    };
  }
}