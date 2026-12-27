import 'package:get/get.dart';
import '../../profile/domain/entities/user_entity.dart';
import '../domain/usecases/barista_use_cases.dart';

class BaristaManagementController extends GetxController {
  BaristaManagementController({
    required this.getBaristasUseCase,
    required this.createBaristaUseCase,
    required this.getBaristaDetailUseCase,
    required this.updateBaristaUseCase,
    required this.deleteBaristaUseCase,
  });

  final GetBaristasUseCase getBaristasUseCase;
  final CreateBaristaUseCase createBaristaUseCase;
  final GetBaristaDetailUseCase getBaristaDetailUseCase;
  final UpdateBaristaUseCase updateBaristaUseCase;
  final DeleteBaristaUseCase deleteBaristaUseCase;

  final RxList<UserEntity> baristas = <UserEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchBaristas();
  }

  Future<void> fetchBaristas() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final list = await getBaristasUseCase.execute();
      baristas.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createBarista({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
    DayOff? dayOff,
    List<String> skills = const [],
    bool isActive = true,
  }) async {
    isLoading.value = true;
    try {
      final newBarista = await createBaristaUseCase.execute(
        firstName: firstName,
        lastName: lastName,
        mobileNumber: mobileNumber,
        password: password,
        dayOff: dayOff,
        skills: skills,
        isActive: isActive,
      );
      baristas.add(newBarista);
      return true;
    } catch (e) {
      Get.snackbar('خطا', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateBarista(
    int id, {
    String? firstName,
    String? lastName,
    String? mobileNumber,
    String? password,
    DayOff? dayOff,
    List<String>? skills,
    bool? isActive,
  }) async {
    isLoading.value = true;
    try {
      final updated = await updateBaristaUseCase.execute(
        id,
        firstName: firstName,
        lastName: lastName,
        mobileNumber: mobileNumber,
        password: password,
        dayOff: dayOff,
        skills: skills,
        isActive: isActive,
        isPatch: true,
      );
      final index = baristas.indexWhere((b) => b.id == id);
      if (index >= 0) baristas[index] = updated;
      return true;
    } catch (e) {
      Get.snackbar('خطا', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deleteBarista(int id) async {
    isLoading.value = true;
    try {
      await deleteBaristaUseCase.execute(id);
      baristas.removeWhere((b) => b.id == id);
      return true;
    } catch (e) {
      Get.snackbar('خطا', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
