import 'package:equatable/equatable.dart';

/// Profile entity with skill proficiencies and assignment scores.
class Profile extends Equatable {
  final String userName;
  final String level;
  final int totalXp;
  final int streakDays;
  final SkillProficiency skills;
  final List<AssignmentResult> recentAssignments;
  final String nextStepStrategy;
  final List<Achievement> achievements;
  final String? avatarUrl;

  const Profile({
    required this.userName,
    required this.level,
    required this.totalXp,
    required this.streakDays,
    required this.skills,
    required this.recentAssignments,
    required this.nextStepStrategy,
    this.achievements = const [],
    this.avatarUrl,
  });

  @override
  List<Object?> get props =>
      [userName, level, totalXp, streakDays, skills, recentAssignments, achievements, avatarUrl];
}

/// Skill proficiency levels.
class SkillProficiency extends Equatable {
  final double reading;   // 0.0 to 1.0
  final double writing;   // 0.0 to 1.0
  final double speaking;  // 0.0 to 1.0
  final double listening; // 0.0 to 1.0

  const SkillProficiency({
    required this.reading,
    required this.writing,
    required this.speaking,
    required this.listening,
  });

  @override
  List<Object?> get props => [reading, writing, speaking, listening];
}

/// Assignment result for grades listing.
class AssignmentResult extends Equatable {
  final String title;
  final String type;
  final double score; // 0.0 to 1.0 (percentage)
  final String date;

  const AssignmentResult({
    required this.title,
    required this.type,
    required this.score,
    required this.date,
  });

  @override
  List<Object?> get props => [title, type, score, date];
}

/// Badge or achievement earned by the user.
class Achievement extends Equatable {
  final String id;
  final String title;
  final String description;
  final String iconUrl;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconUrl,
    required this.isUnlocked,
  });

  @override
  List<Object?> get props => [id, title, description, iconUrl, isUnlocked];
}
