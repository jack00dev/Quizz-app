class PhaseModel {
  final String? id;
  final String title;
  final String? description;
  final int pointsPerQuestion;
  final String niveau;

  PhaseModel({
    this.id,
    required this.title,
    this.description,
    required this.pointsPerQuestion,
    this.niveau = 'débutant',
  });

  factory PhaseModel.fromJson(Map<String, dynamic> json) {
    int parsePoints(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return PhaseModel(
      id: json['id']?.toString(),
      title: json['title'] ?? '',
      description: json['description'],
      pointsPerQuestion: parsePoints(json['points_per_question']),
      niveau: json['niveau'] ?? 'débutant',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'points_per_question': pointsPerQuestion,
      'niveau': niveau,
    };
  }
}
