import 'package:cafe_app/feature/profile/domain/entities/user_entity.dart';

abstract class PlatformRepository {
  // Users
  Future<List<UserEntity>> getPlatformUsers({String? search, String? ordering});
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
  });
  Future<UserEntity> getPlatformUserDetail(int id);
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
  });
  Future<void> deletePlatformUser(int id);

  // Supervisors
  Future<List<UserEntity>> getSupervisors({String? search, String? ordering});
  Future<UserEntity> createSupervisor({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required int cafeId,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  });

  // Cafes
  Future<List<CafeEntity>> getCafes({String? search, String? ordering});
  Future<CafeEntity> createCafe({
    required String name,
    required String managerMobileNumber,
    required String address,
    bool isActive = true,
  });
  Future<CafeEntity> getCafeDetail(int id);
  Future<CafeEntity> updateCafe(
    int id, {
    String? name,
    String? managerMobileNumber,
    String? address,
    bool? isActive,
    bool isPatch = true,
  });
  Future<void> deleteCafe(int id);
}
