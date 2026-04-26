import 'skill_model.dart';

class ProfileModel {
  final String bio;
  final String avatarUrl;
  final String location;

  ProfileModel({
    required this.bio,
    required this.avatarUrl,
    required this.location,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        bio: json['bio'] ?? '',
        avatarUrl: json['avatar_url'] ?? '',
        location: json['location'] ?? '',
      );
}

class UserModel {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final ProfileModel? profile;
  final List<UserSkillModel> offerSkills;
  final List<UserSkillModel> learnSkills;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.profile,
    required this.offerSkills,
    required this.learnSkills,
  });

  String get displayName {
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : username;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        username: json['username'] ?? '',
        email: json['email'] ?? '',
        firstName: json['first_name'] ?? '',
        lastName: json['last_name'] ?? '',
        profile: json['profile'] != null
            ? ProfileModel.fromJson(json['profile'])
            : null,
        offerSkills: (json['offer_skills'] as List<dynamic>? ?? [])
            .map((e) => UserSkillModel.fromJson(e))
            .toList(),
        learnSkills: (json['learn_skills'] as List<dynamic>? ?? [])
            .map((e) => UserSkillModel.fromJson(e))
            .toList(),
      );
}
