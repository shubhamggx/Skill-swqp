import 'user_model.dart';
import 'skill_model.dart';

class MatchModel {
  final UserModel user;
  final int matchScore;
  final bool isMutual;
  final List<SkillModel> theyCanTeachYou;
  final List<SkillModel> youCanTeachThem;

  MatchModel({
    required this.user,
    required this.matchScore,
    required this.isMutual,
    required this.theyCanTeachYou,
    required this.youCanTeachThem,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) => MatchModel(
        user: UserModel.fromJson(json['user']),
        matchScore: json['match_score'] ?? 0,
        isMutual: json['is_mutual'] ?? false,
        theyCanTeachYou: (json['they_can_teach_you'] as List<dynamic>? ?? [])
            .map((e) => SkillModel.fromJson(e))
            .toList(),
        youCanTeachThem: (json['you_can_teach_them'] as List<dynamic>? ?? [])
            .map((e) => SkillModel.fromJson(e))
            .toList(),
      );
}
