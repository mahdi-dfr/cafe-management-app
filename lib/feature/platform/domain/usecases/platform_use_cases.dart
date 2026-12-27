import 'package:cafe_app/feature/profile/domain/entities/user_entity.dart';
import '../repositories/platform_repository.dart';

// Platform Users Use Cases
class GetPlatformUsersUseCase {
  GetPlatformUsersUseCase(this._repository);
  final PlatformRepository _repository;

  Future<List<UserEntity>> execute({String? search, String? ordering}) {
    return _repository.getPlatformUsers(search: search, ordering: ordering);
  }
}

class CreatePlatformUserUseCase {
  CreatePlatformUserUseCase(this._repository);
  final PlatformRepository _repository;

  Future<UserEntity> execute({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required UserRole role,
    required int cafeId,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) {
    return _repository.createPlatformUser(
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      role: role,
      cafeId: cafeId,
      password: password,
      dayOff: dayOff,
      skills: skills,
      isActive: isActive,
    );
  }
}

class GetPlatformUserDetailUseCase {
  GetPlatformUserDetailUseCase(this._repository);
  final PlatformRepository _repository;

  Future<UserEntity> execute(int id) => _repository.getPlatformUserDetail(id);
}

class UpdatePlatformUserUseCase {
  UpdatePlatformUserUseCase(this._repository);
  final PlatformRepository _repository;

  Future<UserEntity> execute(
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
  }) {
    return _repository.updatePlatformUser(
      id,
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      role: role,
      cafeId: cafeId,
      password: password,
      dayOff: dayOff,
      skills: skills,
      isActive: isActive,
      isPatch: isPatch,
    );
  }
}

class DeletePlatformUserUseCase {
  DeletePlatformUserUseCase(this._repository);
  final PlatformRepository _repository;

  Future<void> execute(int id) => _repository.deletePlatformUser(id);
}

// Supervisors Use Cases
class GetSupervisorsUseCase {
  GetSupervisorsUseCase(this._repository);
  final PlatformRepository _repository;

  Future<List<UserEntity>> execute({String? search, String? ordering}) {
    return _repository.getSupervisors(search: search, ordering: ordering);
  }
}

class CreateSupervisorUseCase {
  CreateSupervisorUseCase(this._repository);
  final PlatformRepository _repository;

  Future<UserEntity> execute({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required int cafeId,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) {
    return _repository.createSupervisor(
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      cafeId: cafeId,
      password: password,
      dayOff: dayOff,
      skills: skills,
      isActive: isActive,
    );
  }
}

// Cafes Use Cases
class GetCafesUseCase {
  GetCafesUseCase(this._repository);
  final PlatformRepository _repository;

  Future<List<CafeEntity>> execute({String? search, String? ordering}) {
    return _repository.getCafes(search: search, ordering: ordering);
  }
}

class CreateCafeUseCase {
  CreateCafeUseCase(this._repository);
  final PlatformRepository _repository;

  Future<CafeEntity> execute({
    required String name,
    required String managerMobileNumber,
    required String address,
    bool isActive = true,
  }) {
    return _repository.createCafe(
      name: name,
      managerMobileNumber: managerMobileNumber,
      address: address,
      isActive: isActive,
    );
  }
}

class GetCafeDetailUseCase {
  GetCafeDetailUseCase(this._repository);
  final PlatformRepository _repository;

  Future<CafeEntity> execute(int id) => _repository.getCafeDetail(id);
}

class UpdateCafeUseCase {
  UpdateCafeUseCase(this._repository);
  final PlatformRepository _repository;

  Future<CafeEntity> execute(
    int id, {
    String? name,
    String? managerMobileNumber,
    String? address,
    bool? isActive,
    bool isPatch = true,
  }) {
    return _repository.updateCafe(
      id,
      name: name,
      managerMobileNumber: managerMobileNumber,
      address: address,
      isActive: isActive,
      isPatch: isPatch,
    );
  }
}

class DeleteCafeUseCase {
  DeleteCafeUseCase(this._repository);
  final PlatformRepository _repository;

  Future<void> execute(int id) => _repository.deleteCafe(id);
}
