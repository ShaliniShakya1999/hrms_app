import '../core/json_utils.dart';

/// Mirrors `App\Http\Resources\v1\UserResource`.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.type,
    this.avatar,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String? type;
  final String? avatar;
  final String? createdAt;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: Json.intValue(json['id']),
        name: Json.string(json['name'], fallback: 'Employee'),
        email: Json.string(json['email']),
        type: Json.optString(json['type']),
        avatar: Json.optString(json['avatar']),
        createdAt: Json.optString(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'type': type,
        'avatar': avatar,
        'created_at': createdAt,
      };

  String get roleLabel {
    final value = type;
    if (value == null || value.isEmpty) return 'Employee';
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
