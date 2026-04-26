import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../providers/skill_provider.dart';
import '../models/match_model.dart';
import 'user_profile_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final matchState = ref.watch(matchProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D2B),
      appBar: AppBar(
        title: Text(
          'Matches',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1A1A3A),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () async {
              await Navigator.pushNamed(context, '/my-profile');
              ref.read(matchProvider.notifier).load(); // Refresh matches
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              ref.invalidate(matchProvider);
              ref.invalidate(mySkillsProvider);
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: matchState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B9D))),
        error: (err, _) => Center(
          child: Text('Error loading matches: $err', style: const TextStyle(color: Colors.red)),
        ),
        data: (matches) {
          if (matches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 80, color: Colors.white24),
                  const SizedBox(height: 16),
                  Text(
                    'No matches found yet.\nUpdate your profile skills to find matches!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(color: Colors.white60, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                    onPressed: () => Navigator.pushNamed(context, '/my-profile'),
                    child: const Text('Update Profile', style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(matchProvider.notifier).load(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];
                return _MatchCard(match: match);
              },
            ),
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchModel match;

  const _MatchCard({required this.match});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1A1A3A),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserProfileScreen(user: match.user),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF6C63FF),
                    backgroundImage: (match.user.profile?.avatarUrl.isNotEmpty ?? false)
                        ? NetworkImage(match.user.profile!.avatarUrl)
                        : null,
                    child: (match.user.profile?.avatarUrl.isEmpty ?? true)
                        ? Text(match.user.displayName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24))
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          match.user.displayName,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (match.user.profile?.location.isNotEmpty ?? false)
                          Text(
                            match.user.profile!.location,
                            style: GoogleFonts.outfit(color: Colors.white60, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                  if (match.isMutual)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B9D).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFF6B9D)),
                      ),
                      child: Text('Mutual', style: GoogleFonts.outfit(color: const Color(0xFFFF6B9D), fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (match.theyCanTeachYou.isNotEmpty) ...[
                Text('They can teach you:', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: match.theyCanTeachYou
                      .map((s) => Chip(
                            backgroundColor: const Color(0xFF6C63FF).withOpacity(0.2),
                            side: BorderSide.none,
                            label: Text('${s.icon} ${s.name}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              if (match.youCanTeachThem.isNotEmpty) ...[
                Text('You can teach them:', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: match.youCanTeachThem
                      .map((s) => Chip(
                            backgroundColor: const Color(0xFF4CAF50).withOpacity(0.2),
                            side: BorderSide.none,
                            label: Text('${s.icon} ${s.name}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
