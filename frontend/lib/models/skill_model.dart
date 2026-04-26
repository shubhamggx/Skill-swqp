class SkillModel {
  final int id;
  final String name;
  final String slug;
  final String category;
  final String icon;

  SkillModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.category,
    required this.icon,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) => SkillModel(
        id: json['id'],
        name: json['name'],
        slug: json['slug'],
        category: json['category'] ?? 'General',
        icon: json['icon'] ?? '🔧',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'category': category,
        'icon': icon,
      };
}

class UserSkillModel {
  final int id;
  final SkillModel skill;
  final String skillType; // 'offer' or 'learn'
  final String level;
  final String createdAt;

  UserSkillModel({
    required this.id,
    required this.skill,
    required this.skillType,
    required this.level,
    required this.createdAt,
  });

  factory UserSkillModel.fromJson(Map<String, dynamic> json) => UserSkillModel(
        id: json['id'],
        skill: SkillModel.fromJson(json['skill']),
        skillType: json['skill_type'],
        level: json['level'] ?? 'intermediate',
        createdAt: json['created_at'] ?? '',
      );
}
