class TagModel {
  final String id;
  final String name;
  final String color;
  final int noteCount;

  TagModel({
    required this.id,
    required this.name,
    required this.color,
    this.noteCount = 0,
  });

  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      color: json['color'] ?? '#3b82f6',
      noteCount: json['noteCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'noteCount': noteCount,
    };
  }
}

