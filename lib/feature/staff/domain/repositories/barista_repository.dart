import 'package:cafe_app/feature/profile/domain/entities/user_entity.dart';

abstract class BaristaRepository {
  Future<List<UserEntity>> getBaristas();
  Future<UserEntity> createBarista({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  });
  Future<UserEntity> getBaristaDetail(int id);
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
  });
  Future<void> deleteBarista(int id);
}
