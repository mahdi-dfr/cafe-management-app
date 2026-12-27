import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;
  final bool isNetworkError;

  @override
  String toString() => message;
}

class ApiErrorParser {
  ApiErrorParser._();

  static ApiException parse(dynamic error) {
    if (error is DioException) {
      return _parseDioError(error);
    }
    if (error is ApiException) {
      return error;
    }
    return ApiException(message: error?.toString() ?? 'خطای ناشناخته‌ای رخ داده است.');
  }

  static ApiException _parseDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'خطا در برقراری ارتباط با سرور. لطفاً اتصال اینترنت خود را بررسی کنید.',
          isNetworkError: true,
        );

      case DioExceptionType.badResponse:
        final response = error.response;
        final statusCode = response?.statusCode;
        final data = response?.data;

        if (data is Map<String, dynamic>) {
          // Custom response: { "success": false, "message": "...", "errors": {} }
          if (data.containsKey('message') && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
            final message = data['message'] as String;
            final errors = data['errors'] is Map<String, dynamic> ? data['errors'] as Map<String, dynamic> : null;
            return ApiException(message: message, statusCode: statusCode, errors: errors);
          }

          // SimpleJWT or DRF detail error: { "detail": "..." }
          if (data.containsKey('detail') && data['detail'] is String && (data['detail'] as String).trim().isNotEmpty) {
            return ApiException(message: data['detail'] as String, statusCode: statusCode);
          }

          // DRF Field Validation errors: { "field_name": ["Error 1", "Error 2"] }
          final fieldMessages = <String>[];
          final errorsMap = <String, dynamic>{};
          data.forEach((key, value) {
            errorsMap[key] = value;
            if (value is List && value.isNotEmpty) {
              fieldMessages.add('$key: ${value.join(', ')}');
            } else if (value is String) {
              fieldMessages.add('$key: $value');
            }
          });

          if (fieldMessages.isNotEmpty) {
            return ApiException(
              message: fieldMessages.join('\n'),
              statusCode: statusCode,
              errors: errorsMap,
            );
          }
        }

        // Standard HTTP fallback messages by status code
        if (statusCode == 401) {
          return const ApiException(message: 'نشست شما منقضی شده است. لطفاً مجدداً وارد شوید.', statusCode: 401);
        } else if (statusCode == 403) {
          return const ApiException(message: 'شما دسترسی لازم برای انجام این عملیات را ندارید.', statusCode: 403);
        } else if (statusCode == 404) {
          return const ApiException(message: 'اطلاعات درخواستی یافت نشد.', statusCode: 404);
        } else if (statusCode != null && statusCode >= 500) {
          return ApiException(message: 'خطای سرور ($statusCode). لطفاً بعداً تلاش کنید.', statusCode: statusCode);
        }

        return ApiException(message: 'پاسخ معتبری از سرور دریافت نشد ($statusCode).', statusCode: statusCode);

      case DioExceptionType.cancel:
        return const ApiException(message: 'درخواست لغو شد.');

      case DioExceptionType.badCertificate:
        return const ApiException(message: 'گواهی امنیتی سرور نامعتبر است.');

      case DioExceptionType.unknown:
      default:
        if (error.error != null && error.error.toString().contains('SocketException')) {
          return const ApiException(
            message: 'عدم دسترسی به شبکه. لطفاً اتصال اینترنت خود را بررسی کنید.',
            isNetworkError: true,
          );
        }
        return ApiException(message: error.message ?? 'خطای نامشخص در ارتباط با شبکه.');
    }
  }
}
