import 'package:equatable/equatable.dart';

/// User entity for authentication and profile.
class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String level; // A1, A2, B1, B2
  final int streakDays;
  final int totalXp;
  final String? avatarUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.level,
    this.streakDays = 0,
    this.totalXp = 0,
    this.avatarUrl,
  });

  factory User.fromMap(Map<String, dynamic> map, {String? email}) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Scholar',
      email: email ?? map['email'] ?? '',
      level: map['level'] ?? 'A1',
      streakDays: map['streak_days'] ?? 0,
      totalXp: map['total_xp'] ?? 0,
      avatarUrl: map['avatar_url'],
    );
  }

  User copyWith({
    String? name,
    String? level,
    int? streakDays,
    int? totalXp,
    String? avatarUrl,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      totalXp: totalXp ?? this.totalXp,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, email, level, streakDays, totalXp, avatarUrl];
}
