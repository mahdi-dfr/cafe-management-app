import 'package:cafe_app/core/network/api_error_parser.dart';
import 'package:cafe_app/feature/profile/data/models/user_model.dart';
import 'package:cafe_app/feature/profile/domain/entities/user_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiErrorParser Tests', () {
    test('parses custom backend response message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/auth/login/'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login/'),
          statusCode: 400,
          data: {
            'success': false,
            'message': 'شماره موبایل یا گذرواژه نادرست است.',
            'errors': {},
          },
        ),
      );

      final exception = ApiErrorParser.parse(dioException);
      expect(exception.message, 'شماره موبایل یا گذرواژه نادرست است.');
      expect(exception.statusCode, 400);
    });

    test('parses DRF field errors', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/auth/login/'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login/'),
          statusCode: 400,
          data: {
            'mobile_number': ['این فیلد اجباری است.'],
            'password': ['این فیلد اجباری است.'],
          },
        ),
      );

      final exception = ApiErrorParser.parse(dioException);
      expect(exception.message.contains('mobile_number'), isTrue);
      expect(exception.message.contains('password'), isTrue);
    });

    test('handles connection timeout error', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/account/me/'),
        type: DioExceptionType.connectionTimeout,
      );

      final exception = ApiErrorParser.parse(dioException);
      expect(exception.isNetworkError, isTrue);
      expect(exception.message.contains('ارتباط با سرور'), isTrue);
    });
  });

  group('UserModel Serialization Tests', () {
    test('deserializes UserProfile correctly from JSON', () {
      final json = {
        'id': 12,
        'first_name': 'Ali',
        'last_name': 'Ahmadi',
        'mobile_number': '09123456789',
        'role': 'barista',
        'day_off': 'friday',
        'skills': ['coffee', 'latte'],
        'is_active': true,
        'is_staff': false,
        'created_at': '2026-12-20T10:30:00Z',
        'updated_at': '2026-12-20T10:30:00Z',
      };

      final model = UserModel.fromJson(json);

      expect(model.id, 12);
      expect(model.firstName, 'Ali');
      expect(model.lastName, 'Ahmadi');
      expect(model.fullName, 'Ali Ahmadi');
      expect(model.role, UserRole.barista);
      expect(model.dayOff, DayOff.friday);
      expect(model.skills, ['coffee', 'latte']);
      expect(model.isActive, isTrue);
    });

    test('serializes UserModel to JSON correctly', () {
      const model = UserModel(
        id: 5,
        mobileNumber: '09120000000',
        firstName: 'Reza',
        lastName: 'Karimi',
        role: UserRole.supervisor,
        dayOff: DayOff.monday,
        skills: ['management'],
      );

      final json = model.toJson();

      expect(json['id'], 5);
      expect(json['mobile_number'], '09120000000');
      expect(json['first_name'], 'Reza');
      expect(json['role'], 'supervisor');
      expect(json['day_off'], 'monday');
      expect(json['skills'], ['management']);
    });
  });
}
