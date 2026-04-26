import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';

class MatchNotifier extends StateNotifier<AsyncValue<List<MatchModel>>> {
  MatchNotifier() : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final matches = await MatchService().getMatches();
      state = AsyncValue.data(matches);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final matchProvider =
    StateNotifierProvider.autoDispose<MatchNotifier, AsyncValue<List<MatchModel>>>(
  (ref) => MatchNotifier(),
);
