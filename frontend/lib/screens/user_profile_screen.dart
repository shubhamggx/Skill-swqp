import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../models/skill_model.dart';

class UserProfileScreen extends ConsumerWidget {
  final UserModel user;

  const UserProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D2B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          user.displayName,
          style: GoogleFonts.outfit(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFF6C63FF),
                backgroundImage: (user.profile?.avatarUrl.isNotEmpty ?? false)
                    ? NetworkImage(user.profile!.avatarUrl)
                    : null,
                child: (user.profile?.avatarUrl.isEmpty ?? true)
                    ? Text(user.displayName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 48))
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.displayName,
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (user.profile?.location.isNotEmpty ?? false) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, color: Colors.white60, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    user.profile!.location,
                    style: GoogleFonts.outfit(color: Colors.white60),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            if (user.profile?.bio.isNotEmpty ?? false) ...[
              Text(
                user.profile!.bio,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 32),
            ],
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B9D),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // Connect functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Send Connect Request - Coming Soon')),
                  );
                },
                icon: const Icon(Icons.handshake, color: Colors.white),
                label: Text('Connect',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    )),
              ),
            ),
            const SizedBox(height: 32),
            _buildSkillSection('Offers to Teach', user.offerSkills, const Color(0xFF6C63FF)),
            const SizedBox(height: 24),
            _buildSkillSection('Wants to Learn', user.learnSkills, const Color(0xFF4CAF50)),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillSection(String title, List<UserSkillModel> skills, Color color) {
    if (skills.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills
                .map((skill) => Chip(
                      backgroundColor: color.withOpacity(0.2),
                      side: BorderSide.none,
                      label: Text('${skill.skill.icon} ${skill.skill.name}',
                          style: const TextStyle(color: Colors.white)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
