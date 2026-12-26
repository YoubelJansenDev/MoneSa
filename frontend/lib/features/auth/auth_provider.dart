import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';

class AuthState {
  const AuthState({
    required this.initialized,
    required this.authenticated,
    this.username,
    this.loading = false,
    this.error,
  });

  final bool initialized;
  final bool authenticated;
  final String? username;
  final bool loading;
  final String? error;

  AuthState copyWith({
    bool? initialized,
    bool? authenticated,
    String? username,
    bool? loading,
    String? error,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      authenticated: authenticated ?? this.authenticated,
      username: username ?? this.username,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(_bootstrap);
    return const AuthState(initialized: false, authenticated: false);
  }

  Future<void> _bootstrap() async {
    final token = await ref.read(tokenStorageProvider).readAccessToken();
    state = AuthState(
      initialized: true,
      authenticated: token != null && token.isNotEmpty,
    );
  }

  Future<bool> login({required String username, required String password}) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final resp = await dio.post<Map<String, dynamic>>(
        '/api/v1/auth/login',
        data: {
          'username': username.trim(),
          'password': password,
          'device_name': 'MoneSa Flutter',
        },
      );
      final data = resp.data;
      final access = data?['access_token'] as String?;
      final refresh = data?['refresh_token'] as String?;
      if (access == null || refresh == null) {
        state = state.copyWith(loading: false, error: 'Respons login tidak valid.');
        return false;
      }

      await ref.read(tokenStorageProvider).save(accessToken: access, refreshToken: refresh);
      final user = data?['user'] as Map<String, dynamic>?;
      state = AuthState(
        initialized: true,
        authenticated: true,
        username: user?['username'] as String? ?? username.trim(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: friendlyApiError(e));
      return false;
    }
  }

  Future<String?> changePassword({required String oldPassword, required String newPassword}) async {
    try {
      final dio = ref.read(dioProvider);
      await dio.put<void>(
        '/api/v1/auth/password',
        data: {'old_password': oldPassword, 'new_password': newPassword},
      );
      return null;
    } catch (e) {
      return friendlyApiError(e);
    }
  }

  Future<void> logout() async {
    final storage = ref.read(tokenStorageProvider);
    final refresh = await storage.readRefreshToken();
    try {
      await ref.read(dioProvider).post<void>(
        '/api/v1/auth/logout',
        data: {'refresh_token': refresh ?? ''},
      );
    } catch (_) {
      // Clear local session regardless of network state.
    }
    await storage.clear();
    state = const AuthState(initialized: true, authenticated: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
