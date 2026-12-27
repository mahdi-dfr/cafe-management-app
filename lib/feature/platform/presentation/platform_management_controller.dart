import 'package:get/get.dart';
import '../../profile/domain/entities/user_entity.dart';
import '../domain/usecases/platform_use_cases.dart';

class PlatformManagementController extends GetxController {
  PlatformManagementController({
    required this.getPlatformUsersUseCase,
    required this.createPlatformUserUseCase,
    required this.getPlatformUserDetailUseCase,
    required this.updatePlatformUserUseCase,
    required this.deletePlatformUserUseCase,
    required this.getSupervisorsUseCase,
    required this.createSupervisorUseCase,
    required this.getCafesUseCase,
    required this.createCafeUseCase,
    required this.getCafeDetailUseCase,
    required this.updateCafeUseCase,
    required this.deleteCafeUseCase,
  });

  final GetPlatformUsersUseCase getPlatformUsersUseCase;
  final CreatePlatformUserUseCase createPlatformUserUseCase;
  final GetPlatformUserDetailUseCase getPlatformUserDetailUseCase;
  final UpdatePlatformUserUseCase updatePlatformUserUseCase;
  final DeletePlatformUserUseCase deletePlatformUserUseCase;

  final GetSupervisorsUseCase getSupervisorsUseCase;
  final CreateSupervisorUseCase createSupervisorUseCase;

  final GetCafesUseCase getCafesUseCase;
  final CreateCafeUseCase createCafeUseCase;
  final GetCafeDetailUseCase getCafeDetailUseCase;
  final UpdateCafeUseCase updateCafeUseCase;
  final DeleteCafeUseCase deleteCafeUseCase;

  final RxList<UserEntity> users = <UserEntity>[].obs;
  final RxList<UserEntity> supervisors = <UserEntity>[].obs;
  final RxList<CafeEntity> cafes = <CafeEntity>[].obs;

  final RxBool isLoadingUsers = false.obs;
  final RxBool isLoadingSupervisors = false.obs;
  final RxBool isLoadingCafes = false.obs;

  Future<void> fetchPlatformUsers({String? search, String? ordering}) async {
    isLoadingUsers.value = true;
    try {
      final result = await getPlatformUsersUseCase.execute(search: search, ordering: ordering);
      users.assignAll(result);
    } catch (e) {
      Get.snackbar('خطا', e.toString());
    } finally {
      isLoadingUsers.value = false;
    }
  }

  Future<void> fetchSupervisors({String? search, String? ordering}) async {
    isLoadingSupervisors.value = true;
    try {
      final result = await getSupervisorsUseCase.execute(search: search, ordering: ordering);
      supervisors.assignAll(result);
    } catch (e) {
      Get.snackbar('خطا', e.toString());
    } finally {
      isLoadingSupervisors.value = false;
    }
  }

  Future<void> fetchCafes({String? search, String? ordering}) async {
    isLoadingCafes.value = true;
    try {
      final result = await getCafesUseCase.execute(search: search, ordering: ordering);
      cafes.assignAll(result);
    } catch (e) {
      Get.snackbar('خطا', e.toString());
    } finally {
      isLoadingCafes.value = false;
    }
  }

  Future<bool> createCafe({
    required String name,
    required String managerMobileNumber,
    required String address,
    bool isActive = true,
  }) async {
    isLoadingCafes.value = true;
    try {
      final newCafe = await createCafeUseCase.execute(
        name: name,
        managerMobileNumber: managerMobileNumber,
        address: address,
        isActive: isActive,
      );
      cafes.add(newCafe);
      return true;
    } catch (e) {
      Get.snackbar('خطا', e.toString());
      return false;
    } finally {
      isLoadingCafes.value = false;
    }
  }

  Future<bool> deleteCafe(int id) async {
    isLoadingCafes.value = true;
    try {
      await deleteCafeUseCase.execute(id);
      cafes.removeWhere((c) => c.id == id);
      return true;
    } catch (e) {
      Get.snackbar('خطا', e.toString());
      return false;
    } finally {
      isLoadingCafes.value = false;
    }
  }
}
