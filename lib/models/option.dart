class OptionModel {
  final String? id;
  final String questionId;
  final String text;
  final bool isCorrect;

  OptionModel({
    this.id,
    required this.questionId,
    required this.text,
    required this.isCorrect,
  });

  factory OptionModel.fromJson(Map<String, dynamic> json) {
    return OptionModel(
      id: json['id']?.toString(),
      questionId: json['question_id']?.toString() ?? '',
      text: json['text'] ?? '',
      isCorrect: json['is_correct'] == 1 || json['is_correct'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'text': text,
      'is_correct': isCorrect ? 1 : 0,
    };
  }
}