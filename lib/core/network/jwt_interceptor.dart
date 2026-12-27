import 'dart:async';
import 'package:dio/dio.dart';
import '../storage/auth_storage.dart';
import 'api_constants.dart';

class JwtInterceptor extends Interceptor {
  JwtInterceptor({
    required this.authStorage,
    required this.refreshDio,
    required this.onUnauthenticated,
  });

  final AuthStorage authStorage;
  final Dio refreshDio;
  final Future<void> Function() onUnauthenticated;

  bool _isRefreshing = false;
  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip token attachment for login and refresh endpoints
    final isAuthEndpoint = options.path.contains(ApiConstants.login) || options.path.contains(ApiConstants.refreshToken);
    if (!isAuthEndpoint) {
      final token = await authStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final statusCode = response?.statusCode;
    final requestOptions = err.requestOptions;

    final isAuthEndpoint = requestOptions.path.contains(ApiConstants.login) ||
        requestOptions.path.contains(ApiConstants.refreshToken);

    // Only attempt refresh for HTTP 401 on non-auth endpoints
    if (statusCode != 401 || isAuthEndpoint) {
      return handler.next(err);
    }

    // Prevent infinite retry loop (retry each request at most once)
    final hasBeenRetried = requestOptions.extra['retried'] == true;
    if (hasBeenRetried) {
      return handler.next(err);
    }

    requestOptions.extra['retried'] = true;

    try {
      final newAccessToken = await _refreshTokenSynchronized();
      if (newAccessToken == null || newAccessToken.isEmpty) {
        await _handleSessionExpiry();
        return handler.next(err);
      }

      // Retry original request with newly issued access token
      requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final clonedDio = Dio();
      final retriedResponse = await clonedDio.fetch(requestOptions);
      return handler.resolve(retriedResponse);
    } catch (refreshError) {
      if (refreshError is DioException && refreshError.response?.statusCode == 401) {
        await _handleSessionExpiry();
      }
      return handler.next(err);
    }
  }

  Future<String?> _refreshTokenSynchronized() async {
    if (_isRefreshing) {
      // Wait for ongoing refresh to complete
      return await _refreshCompleter?.future;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await authStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _refreshCompleter?.complete(null);
        return null;
      }

      final response = await refreshDio.post(
        '${ApiConstants.baseUrl}${ApiConstants.refreshToken}',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final newAccess = response.data['access'] as String?;
        final newRefresh = response.data['refresh'] as String?;

        if (newAccess != null && newAccess.isNotEmpty) {
          await authStorage.saveAccessToken(newAccess);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await authStorage.saveRefreshToken(newRefresh);
          }
          _refreshCompleter?.complete(newAccess);
          return newAccess;
        }
      }

      _refreshCompleter?.complete(null);
      return null;
    } catch (e) {
      _refreshCompleter?.complete(null);
      rethrow;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _handleSessionExpiry() async {
    await authStorage.clearAuthData();
    await onUnauthenticated();
  }
}
