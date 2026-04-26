import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/storage.dart';

// ── Auth State ─────────────────────────────────────────────────────────────

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? error,
    bool? isLoading,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
        isLoading: isLoading ?? this.isLoading,
      );
}

// ── Auth Notifier ──────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _init();
  }

  final _auth = AuthService();
  final _profile = ProfileService();

  Future<void> _init() async {
    final hasToken = await SecureStorage.hasToken();
    if (hasToken) {
      final user = await _profile.getMyProfile();
      if (user != null) {
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } else {
        await SecureStorage.clearAll();
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _auth.login(email: email, password: password);
    if (result['success']) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: result['user'],
        isLoading: false,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, error: result['error']);
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _auth.register(
        username: username, email: email, password: password);
    if (result['success']) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: result['user'],
        isLoading: false,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, error: result['error']);
    return false;
  }

  Future<void> logout() async {
    await _auth.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void refreshUser(UserModel user) {
    state = state.copyWith(user: user);
  }

  void clearError() => state = state.copyWith(error: null);
}

// ── Providers ──────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
