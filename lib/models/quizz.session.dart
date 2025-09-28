import 'package:quizz_app/models/option.dart';

class QuizSession {
  final DateTime date;
  final String themeTitle;
  final int score;
  final int maxScore;
  final double percentage;
  final List<QuestionSummary> questions;

  QuizSession({
    required this.date,
    required this.themeTitle,
    required this.score,
    required this.maxScore,
    required this.percentage,
    required this.questions,
  });
}

class QuestionSummary {
  final String content;
  final List<OptionModel> selectedOptions;
  final int points;

  QuestionSummary({
    required this.content,
    required this.selectedOptions,
    required this.points,
  });
}