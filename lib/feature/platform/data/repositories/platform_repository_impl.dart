import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../profile/data/models/user_model.dart';
import '../../../profile/domain/entities/user_entity.dart';
import '../../domain/repositories/platform_repository.dart';

class PlatformRepositoryImpl implements PlatformRepository {
  PlatformRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  // --- Platform Users ---
  @override
  Future<List<UserEntity>> getPlatformUsers({String? search, String? ordering}) async {
    final queryParams = <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (ordering != null && ordering.isNotEmpty) 'ordering': ordering,
    };
    final response = await apiClient.get(
      ApiConstants.platformUsers,
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is List) {
      return data.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<UserEntity> createPlatformUser({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required UserRole role,
    required int cafeId,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) async {
    final body = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'mobile_number': mobileNumber,
      'role': role.value,
      'cafe': cafeId,
      'password': password,
      if (dayOff != null) 'day_off': dayOff.value,
      'skills': skills,
      'is_active': isActive,
    };

    final response = await apiClient.post(ApiConstants.platformUsers, data: body);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> getPlatformUserDetail(int id) async {
    final response = await apiClient.get(ApiConstants.platformUserDetail(id));
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> updatePlatformUser(
    int id, {
    String? firstName,
    String? lastName,
    String? mobileNumber,
    UserRole? role,
    int? cafeId,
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
      if (role != null) 'role': role.value,
      if (cafeId != null) 'cafe': cafeId,
      if (password != null && password.isNotEmpty) 'password': password,
      if (dayOff != null) 'day_off': dayOff.value,
      if (skills != null) 'skills': skills,
      if (isActive != null) 'is_active': isActive,
    };

    final endpoint = ApiConstants.platformUserDetail(id);
    final response = isPatch
        ? await apiClient.patch(endpoint, data: body)
        : await apiClient.put(endpoint, data: body);

    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deletePlatformUser(int id) async {
    await apiClient.delete(ApiConstants.platformUserDetail(id));
  }

  // --- Supervisors ---
  @override
  Future<List<UserEntity>> getSupervisors({String? search, String? ordering}) async {
    final queryParams = <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (ordering != null && ordering.isNotEmpty) 'ordering': ordering,
    };
    final response = await apiClient.get(
      ApiConstants.platformSupervisors,
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is List) {
      return data.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<UserEntity> createSupervisor({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required int cafeId,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) async {
    final body = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'mobile_number': mobileNumber,
      'cafe': cafeId,
      'password': password,
      if (dayOff != null) 'day_off': dayOff.value,
      'skills': skills,
      'is_active': isActive,
    };

    final response = await apiClient.post(ApiConstants.platformSupervisors, data: body);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Platform Cafes ---
  @override
  Future<List<CafeEntity>> getCafes({String? search, String? ordering}) async {
    final queryParams = <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (ordering != null && ordering.isNotEmpty) 'ordering': ordering,
    };
    final response = await apiClient.get(
      ApiConstants.platformCafes,
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is List) {
      return data.map((json) => CafeModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<CafeEntity> createCafe({
    required String name,
    required String managerMobileNumber,
    required String address,
    bool isActive = true,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'manager_mobile_number': managerMobileNumber,
      'address': address,
      'is_active': isActive,
    };

    final response = await apiClient.post(ApiConstants.platformCafes, data: body);
    return CafeModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CafeEntity> getCafeDetail(int id) async {
    final response = await apiClient.get(ApiConstants.platformCafeDetail(id));
    return CafeModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CafeEntity> updateCafe(
    int id, {
    String? name,
    String? managerMobileNumber,
    String? address,
    bool? isActive,
    bool isPatch = true,
  }) async {
    final body = <String, dynamic>{
      if (name != null) 'name': name,
      if (managerMobileNumber != null) 'manager_mobile_number': managerMobileNumber,
      if (address != null) 'address': address,
      if (isActive != null) 'is_active': isActive,
    };

    final endpoint = ApiConstants.platformCafeDetail(id);
    final response = isPatch
        ? await apiClient.patch(endpoint, data: body)
        : await apiClient.put(endpoint, data: body);

    return CafeModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteCafe(int id) async {
    await apiClient.delete(ApiConstants.platformCafeDetail(id));
  }
}
