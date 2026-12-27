import 'package:dio/dio.dart';
import '../storage/auth_storage.dart';
import 'api_constants.dart';
import 'api_error_parser.dart';
import 'jwt_interceptor.dart';

class ApiClient {
  ApiClient({
    required this.authStorage,
    required this.onUnauthenticated,
    String? baseUrl,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: baseUrl ?? ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _refreshDio = Dio(baseOptions);

    _dio = Dio(baseOptions);
    _dio.interceptors.add(
      JwtInterceptor(
        authStorage: authStorage,
        refreshDio: _refreshDio,
        onUnauthenticated: onUnauthenticated,
      ),
    );
  }

  final AuthStorage authStorage;
  final Future<void> Function() onUnauthenticated;
  late final Dio _dio;
  late final Dio _refreshDio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
