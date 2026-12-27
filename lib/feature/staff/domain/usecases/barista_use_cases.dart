import 'package:cafe_app/feature/profile/domain/entities/user_entity.dart';
import '../repositories/barista_repository.dart';

class GetBaristasUseCase {
  GetBaristasUseCase(this._repository);
  final BaristaRepository _repository;

  Future<List<UserEntity>> execute() => _repository.getBaristas();
}

class CreateBaristaUseCase {
  CreateBaristaUseCase(this._repository);
  final BaristaRepository _repository;

  Future<UserEntity> execute({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) {
    return _repository.createBarista(
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      password: password,
      dayOff: dayOff,
      skills: skills,
      isActive: isActive,
    );
  }
}

class GetBaristaDetailUseCase {
  GetBaristaDetailUseCase(this._repository);
  final BaristaRepository _repository;

  Future<UserEntity> execute(int id) => _repository.getBaristaDetail(id);
}

class UpdateBaristaUseCase {
  UpdateBaristaUseCase(this._repository);
  final BaristaRepository _repository;

  Future<UserEntity> execute(
    int id, {
    String? firstName,
    String? lastName,
    String? mobileNumber,
    String? password,
    DayOff? dayOff,
    List<String>? skills,
    bool? isActive,
    bool isPatch = true,
  }) {
    return _repository.updateBarista(
      id,
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      password: password,
      dayOff: dayOff,
      skills: skills,
      isActive: isActive,
      isPatch: isPatch,
    );
  }
}

class DeleteBaristaUseCase {
  DeleteBaristaUseCase(this._repository);
  final BaristaRepository _repository;

  Future<void> execute(int id) => _repository.deleteBarista(id);
}
