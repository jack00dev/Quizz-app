class AnswerModel {
  final String id;
  final String userId;
  final String questionId;
  final String optionId;
  final String themeId;
  final String phaseId;
  final int score;
  final int total;
  final DateTime? createdAt;

  AnswerModel({
    required this.id,
    required this.userId,
    required this.questionId,
    required this.optionId,
    required this.themeId,
    required this.phaseId,
    required this.score,
    required this.total,
    this.createdAt,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      questionId: json['question_id']?.toString() ?? '',
      optionId: json['option_id']?.toString() ?? '',
      themeId: json['theme_id']?.toString() ?? '',
      phaseId: json['phase_id']?.toString() ?? '',
      score: _parseInt(json['score']),
      total: _parseInt(json['total']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'question_id': questionId,
      'option_id': optionId,
      'theme_id': themeId,
      'phase_id': phaseId,
      'score': score,
      'total': total,
      // On peut laisser Laravel gérer created_at
    };
  }
}
