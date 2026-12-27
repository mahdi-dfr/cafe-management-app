import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../profile/data/models/user_model.dart';
import '../../../profile/domain/entities/user_entity.dart';
import '../../domain/repositories/barista_repository.dart';

class BaristaRepositoryImpl implements BaristaRepository {
  BaristaRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<UserEntity>> getBaristas() async {
    final response = await apiClient.get(ApiConstants.users);
    final data = response.data;
    if (data is List) {
      return data.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<UserEntity> createBarista({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) async {
    final body = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'mobile_number': mobileNumber,
      'password': password,
      if (dayOff != null) 'day_off': dayOff.value,
      'skills': skills,
      'is_active': isActive,
    };

    final response = await apiClient.post(ApiConstants.users, data: body);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> getBaristaDetail(int id) async {
    final response = await apiClient.get(ApiConstants.userDetail(id));
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> updateBarista(
    int id, {
    String? firstName,
    String? lastName,
    String? mobileNumber,
    String? password,
    DayOff? dayOff,
    List<String>? skills,
    bool? isActive,
    bool isPatch = true,
  }) async {
    final body = <String, dynamic>{
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (mobileNumber != null) 'mobile_number': mobileNumber,
      if (password != null && password.isNotEmpty) 'password': password,
      if (dayOff != null) 'day_off': dayOff.value,
      if (skills != null) 'skills': skills,
      if (isActive != null) 'is_active': isActive,
    };

    final endpoint = ApiConstants.userDetail(id);
    final response = isPatch
        ? await apiClient.patch(endpoint, data: body)
        : await apiClient.put(endpoint, data: body);

    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBarista(int id) async {
    await apiClient.delete(ApiConstants.userDetail(id));
  }
}
