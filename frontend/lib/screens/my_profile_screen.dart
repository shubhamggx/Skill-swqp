import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/skill_provider.dart';
import '../services/profile_service.dart';
import '../models/skill_model.dart';
import '../models/user_model.dart';

class MyProfileScreen extends ConsumerStatefulWidget {
  const MyProfileScreen({super.key});

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends ConsumerState<MyProfileScreen> {
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  final _avatarUrlController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user?.profile != null) {
      _bioController.text = user!.profile!.bio;
      _locationController.text = user.profile!.location;
      _avatarUrlController.text = user.profile!.avatarUrl;
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    final res = await ProfileService().updateProfile(
      bio: _bioController.text,
      location: _locationController.text,
      avatarUrl: _avatarUrlController.text,
    );
    if (res['success']) {
      ref.read(authProvider.notifier).refreshUser(res['user']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated!')),
        );
      }
    }
    setState(() => _isSaving = false);
  }

  void _showAddSkillDialog(String type) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A3A),
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            final skillsAsync = ref.watch(allSkillsProvider);
            return skillsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
              data: (skills) {
                return ListView.builder(
                  controller: scrollController,
                  itemCount: skills.length,
                  itemBuilder: (context, index) {
                    final skill = skills[index];
                    return ListTile(
                      leading: Text(skill.icon, style: const TextStyle(fontSize: 24)),
                      title: Text(skill.name, style: const TextStyle(color: Colors.white)),
                      onTap: () async {
                        Navigator.pop(context);
                        await ref.read(mySkillsProvider.notifier).addSkill(skill.id, type);
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final mySkillsAsync = ref.watch(mySkillsProvider);

    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D2B),
      appBar: AppBar(
        title: Text('Edit Profile', style: GoogleFonts.outfit(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1A3A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Basic Info', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            TextField(
              controller: _bioController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Bio'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Location (e.g., Remote, NY)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _avatarUrlController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Avatar URL (Optional)'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Info', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(color: Colors.white24),
            const SizedBox(height: 16),

            // SKILLS SECTION
            Text('My Skills', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),

            mySkillsAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error: $err', style: const TextStyle(color: Colors.red)),
              data: (userSkills) {
                final offerSkills = userSkills.where((s) => s.skillType == 'offer').toList();
                final learnSkills = userSkills.where((s) => s.skillType == 'learn').toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('I can teach:', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
                          onPressed: () => _showAddSkillDialog('offer'),
                        )
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: offerSkills.map((s) => _buildRemovableChip(s, const Color(0xFF6C63FF))).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('I want to learn:', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                          onPressed: () => _showAddSkillDialog('learn'),
                        )
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: learnSkills.map((s) => _buildRemovableChip(s, const Color(0xFF4CAF50))).toList(),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemovableChip(UserSkillModel userSkill, Color bgColor) {
    return Chip(
      backgroundColor: bgColor.withOpacity(0.2),
      deleteIconColor: Colors.white70,
      onDeleted: () => ref.read(mySkillsProvider.notifier).removeSkill(userSkill.id),
      label: Text('${userSkill.skill.icon} ${userSkill.skill.name}', style: const TextStyle(color: Colors.white)),
      side: BorderSide.none,
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24),
      filled: true,
      fillColor: Colors.white10,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
