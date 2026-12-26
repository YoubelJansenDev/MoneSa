import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Base URL injected at build/run time via --dart-define=API_BASE_URL=https://...
/// Never store secrets or DB credentials in Flutter frontend code (SECURITY.md #1).
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

const String _kAccessTokenKey = 'monesa_access_token';
const String _kRefreshTokenKey = 'monesa_refresh_token';

class TokenStorage {
  const TokenStorage(this._storage);
  final FlutterSecureStorage _storage;

  Future<void> save({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _kAccessTokenKey, value: accessToken);
    await _storage.write(key: _kRefreshTokenKey, value: refreshToken);
  }

  Future<String?> readAccessToken() => _storage.read(key: _kAccessTokenKey);
  Future<String?> readRefreshToken() => _storage.read(key: _kRefreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: _kAccessTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return const TokenStorage(FlutterSecureStorage());
});

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final isAuthRoute = error.requestOptions.path.startsWith('/api/v1/auth/');
        if (error.response?.statusCode == 401 && !isAuthRoute) {
          final refresh = await storage.readRefreshToken();
          if (refresh != null && refresh.isNotEmpty) {
            try {
              final refreshDio = Dio(BaseOptions(baseUrl: apiBaseUrl));
              final resp = await refreshDio.post<Map<String, dynamic>>(
                '/api/v1/auth/refresh',
                data: {'refresh_token': refresh, 'device_name': 'MoneSa Flutter'},
              );
              final newAccess = resp.data?['access_token'] as String?;
              final newRefresh = resp.data?['refresh_token'] as String?;
              if (newAccess != null && newRefresh != null) {
                await storage.save(accessToken: newAccess, refreshToken: newRefresh);
                final retryOpts = error.requestOptions;
                retryOpts.headers['Authorization'] = 'Bearer $newAccess';
                final cloned = await dio.fetch<dynamic>(retryOpts);
                return handler.resolve(cloned);
              }
            } catch (_) {
              await storage.clear();
            }
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});

String friendlyApiError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) {
      return data['error'] as String;
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi timeout. Pastikan backend MoneSa sedang berjalan.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Tidak bisa terhubung ke server MoneSa ($apiBaseUrl).';
    }
  }
  return 'Terjadi kesalahan, silakan coba lagi.';
}
