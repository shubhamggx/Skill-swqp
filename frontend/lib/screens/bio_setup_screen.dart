import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/skill_provider.dart';
import '../services/profile_service.dart';
import '../models/skill_model.dart';
import '../models/user_model.dart';

class BioSetupScreen extends ConsumerStatefulWidget {
  const BioSetupScreen({super.key});

  @override
  ConsumerState<BioSetupScreen> createState() => _BioSetupScreenState();
}

class _BioSetupScreenState extends ConsumerState<BioSetupScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _bioController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _firstNameController.text = user.firstName;
      _lastNameController.text = user.lastName;
      if (user.profile != null) {
        _bioController.text = user.profile!.bio;
      }
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    final res = await ProfileService().updateProfile(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      bio: _bioController.text.trim(),
    );
    if (res['success']) {
      ref.read(authProvider.notifier).refreshUser(res['user']);
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: ${res['error']}')),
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
    final mySkillsAsync = ref.watch(mySkillsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D2B),
      appBar: AppBar(
        title: Text('Profile Setup', style: GoogleFonts.outfit(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1A3A),
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome! Let\'s set up your profile.', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text('Tell others about yourself and what you want to swap.', style: GoogleFonts.outfit(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 24),
            
            Text('Name', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _firstNameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDeco('First Name'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _lastNameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDeco('Last Name'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text('Bio', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            TextField(
              controller: _bioController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Short bio about yourself'),
            ),
            const SizedBox(height: 32),
            const Divider(color: Colors.white24),
            const SizedBox(height: 16),

            // SKILLS SECTION
            Text('Your Skills', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
                        Text('I know (Offer):', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16)),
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
            
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Continue to Dashboard', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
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
