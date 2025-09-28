class StatModel {
  final String? id;
  final String userId;
  final String phaseId;
  final int score;
  final int total;

  StatModel({
    this.id,
    required this.userId,
    required this.phaseId,
    required this.score,
    required this.total,
  });

  factory StatModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return StatModel(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? '',
      phaseId: json['phase_id']?.toString() ?? '',
      score: parseInt(json['score']),
      total: parseInt(json['total']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'phase_id': phaseId,
      'score': score,
      'total': total,
    };
  }

  double get percentage => total == 0 ? 0 : (score / total * 100);
}