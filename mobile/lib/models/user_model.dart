class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatar;
  final String theme;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    required this.theme,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
      theme: json['theme'] ?? 'light',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'theme': theme,
    };
  }
}

