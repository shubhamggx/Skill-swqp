import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/skill_model.dart';
import '../services/skill_service.dart';

// ── Skill Catalogue ────────────────────────────────────────────────────────

final allSkillsProvider = FutureProvider<List<SkillModel>>((ref) async {
  return SkillService().getAllSkills();
});

// ── My Skills ──────────────────────────────────────────────────────────────

class MySkillsNotifier extends StateNotifier<AsyncValue<List<UserSkillModel>>> {
  MySkillsNotifier() : super(const AsyncValue.loading()) {
    load();
  }

  final _service = SkillService();

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final skills = await _service.getMySkills();
      state = AsyncValue.data(skills);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> addSkill(int skillId, String type, {String level = 'intermediate'}) async {
    final result = await _service.addSkill(skillId: skillId, skillType: type, level: level);
    if (result['success']) {
      await load();
      return true;
    }
    return false;
  }

  Future<bool> removeSkill(int userSkillId) async {
    final ok = await _service.removeSkill(userSkillId);
    if (ok) await load();
    return ok;
  }
}

final mySkillsProvider =
    StateNotifierProvider.autoDispose<MySkillsNotifier, AsyncValue<List<UserSkillModel>>>(
  (ref) => MySkillsNotifier(),
);
