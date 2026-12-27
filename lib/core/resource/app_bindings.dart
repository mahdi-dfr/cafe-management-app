import 'package:cafe_app/core/network/api_client.dart';
import 'package:cafe_app/core/storage/auth_storage.dart';
import 'package:cafe_app/feature/home/presenation/controller/inventory_controller.dart';
import 'package:cafe_app/feature/home/presenation/controller/personnel_controller.dart';
import 'package:cafe_app/feature/menu/presentation/controller/charter_controller.dart';
import 'package:cafe_app/feature/platform/data/repositories/platform_repository_impl.dart';
import 'package:cafe_app/feature/platform/domain/repositories/platform_repository.dart';
import 'package:cafe_app/feature/platform/domain/usecases/platform_use_cases.dart';
import 'package:cafe_app/feature/platform/presentation/platform_management_controller.dart';
import 'package:cafe_app/feature/profile/data/repositories/auth_repository_impl.dart';
import 'package:cafe_app/feature/profile/domain/repositories/auth_repository.dart';
import 'package:cafe_app/feature/profile/domain/usecases/auth_use_cases.dart';
import 'package:cafe_app/feature/profile/presenation/controller/auth_controller.dart';
import 'package:cafe_app/feature/profile/presenation/controller/login_controller.dart';
import 'package:cafe_app/feature/profile/presenation/controller/password_controller.dart';
import 'package:cafe_app/feature/profile/presenation/controller/profile_controller.dart';
import 'package:cafe_app/feature/staff/data/mock_staff_repository.dart';
import 'package:cafe_app/feature/staff/data/repositories/barista_repository_impl.dart';
import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:cafe_app/feature/staff/domain/repositories/barista_repository.dart';
import 'package:cafe_app/feature/staff/domain/staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/use_cases.dart';
import 'package:cafe_app/feature/staff/domain/usecases/barista_use_cases.dart';
import 'package:cafe_app/feature/staff/presentation/barista_management_controller.dart';
import 'package:cafe_app/feature/staff/presentation/staff_controller.dart';
import 'package:get/get.dart';

import '../../feature/home/presenation/controller/cafe_menu_controller.dart';
import '../../feature/home/presenation/controller/home_controller.dart';
import '../../feature/home/presenation/controller/order_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // 1. Core Storage & Network Infrastructure
    Get.put<AuthStorage>(AuthStorageImpl(), permanent: true);

    Get.put<ApiClient>(
      ApiClient(
        authStorage: Get.find<AuthStorage>(),
        onUnauthenticated: () async {
          if (Get.isRegistered<AuthController>()) {
            await Get.find<AuthController>().logout();
          }
        },
      ),
      permanent: true,
    );

    // 2. Repositories
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        apiClient: Get.find<ApiClient>(),
        authStorage: Get.find<AuthStorage>(),
      ),
      fenix: true,
    );

    Get.lazyPut<ProfileRepository>(
      () => ProfileRepositoryImpl(
        apiClient: Get.find<ApiClient>(),
        authStorage: Get.find<AuthStorage>(),
      ),
      fenix: true,
    );

    Get.lazyPut<BaristaRepository>(
      () => BaristaRepositoryImpl(apiClient: Get.find<ApiClient>()),
      fenix: true,
    );

    Get.lazyPut<PlatformRepository>(
      () => PlatformRepositoryImpl(apiClient: Get.find<ApiClient>()),
      fenix: true,
    );

    // 3. Use Cases
    Get.lazyPut(() => LoginUseCase(Get.find<AuthRepository>()), fenix: true);
    Get.lazyPut(() => LogoutUseCase(Get.find<AuthRepository>()), fenix: true);
    Get.lazyPut(() => RestoreSessionUseCase(Get.find<AuthRepository>()), fenix: true);
    Get.lazyPut(() => GetProfileUseCase(Get.find<ProfileRepository>()), fenix: true);
    Get.lazyPut(() => ChangePasswordUseCase(Get.find<ProfileRepository>()), fenix: true);

    // Barista Use Cases
    Get.lazyPut(() => GetBaristasUseCase(Get.find<BaristaRepository>()), fenix: true);
    Get.lazyPut(() => CreateBaristaUseCase(Get.find<BaristaRepository>()), fenix: true);
    Get.lazyPut(() => GetBaristaDetailUseCase(Get.find<BaristaRepository>()), fenix: true);
    Get.lazyPut(() => UpdateBaristaUseCase(Get.find<BaristaRepository>()), fenix: true);
    Get.lazyPut(() => DeleteBaristaUseCase(Get.find<BaristaRepository>()), fenix: true);

    // Platform Use Cases
    Get.lazyPut(() => GetPlatformUsersUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => CreatePlatformUserUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => GetPlatformUserDetailUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => UpdatePlatformUserUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => DeletePlatformUserUseCase(Get.find<PlatformRepository>()), fenix: true);

    Get.lazyPut(() => GetSupervisorsUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => CreateSupervisorUseCase(Get.find<PlatformRepository>()), fenix: true);

    Get.lazyPut(() => GetCafesUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => CreateCafeUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => GetCafeDetailUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => UpdateCafeUseCase(Get.find<PlatformRepository>()), fenix: true);
    Get.lazyPut(() => DeleteCafeUseCase(Get.find<PlatformRepository>()), fenix: true);

    // 4. Controllers
    Get.put(
      AuthController(
        restoreSessionUseCase: Get.find<RestoreSessionUseCase>(),
        getProfileUseCase: Get.find<GetProfileUseCase>(),
        logoutUseCase: Get.find<LogoutUseCase>(),
      ),
      permanent: true,
    );

    Get.lazyPut(
      () => LoginController(
        loginUseCase: Get.find<LoginUseCase>(),
        getProfileUseCase: Get.find<GetProfileUseCase>(),
        authController: Get.find<AuthController>(),
      ),
      fenix: true,
    );

    Get.lazyPut(
      () => ProfileController(
        getProfileUseCase: Get.find<GetProfileUseCase>(),
        authController: Get.find<AuthController>(),
      ),
      fenix: true,
    );

    Get.lazyPut(
      () => PasswordController(changePasswordUseCase: Get.find<ChangePasswordUseCase>()),
      fenix: true,
    );

    Get.lazyPut(
      () => BaristaManagementController(
        getBaristasUseCase: Get.find<GetBaristasUseCase>(),
        createBaristaUseCase: Get.find<CreateBaristaUseCase>(),
        getBaristaDetailUseCase: Get.find<GetBaristaDetailUseCase>(),
        updateBaristaUseCase: Get.find<UpdateBaristaUseCase>(),
        deleteBaristaUseCase: Get.find<DeleteBaristaUseCase>(),
      ),
      fenix: true,
    );

    Get.lazyPut(
      () => PlatformManagementController(
        getPlatformUsersUseCase: Get.find<GetPlatformUsersUseCase>(),
        createPlatformUserUseCase: Get.find<CreatePlatformUserUseCase>(),
        getPlatformUserDetailUseCase: Get.find<GetPlatformUserDetailUseCase>(),
        updatePlatformUserUseCase: Get.find<UpdatePlatformUserUseCase>(),
        deletePlatformUserUseCase: Get.find<DeletePlatformUserUseCase>(),
        getSupervisorsUseCase: Get.find<GetSupervisorsUseCase>(),
        createSupervisorUseCase: Get.find<CreateSupervisorUseCase>(),
        getCafesUseCase: Get.find<GetCafesUseCase>(),
        createCafeUseCase: Get.find<CreateCafeUseCase>(),
        getCafeDetailUseCase: Get.find<GetCafeDetailUseCase>(),
        updateCafeUseCase: Get.find<UpdateCafeUseCase>(),
        deleteCafeUseCase: Get.find<DeleteCafeUseCase>(),
      ),
      fenix: true,
    );

    // Existing Feature Controllers
    Get.put(HomeController());
    Get.lazyPut(() => PersonnelModificationController(), fenix: true);
    Get.lazyPut(() => InventoryController(), fenix: true);
    Get.lazyPut(() => CharterController(), fenix: true);
    Get.lazyPut(() => CafeMenuController(), fenix: true);
    Get.lazyPut(() => OrderController(), fenix: true);
    Get.lazyPut<StaffRepository>(() => MockStaffRepository(), fenix: true);
    Get.lazyPut<PerformanceCalculator>(() => const PerformanceCalculator(), fenix: true);
    Get.lazyPut<StartTaskUseCase>(
      () => StartTaskUseCase(Get.find<StaffRepository>()),
      fenix: true,
    );
    Get.lazyPut<CompleteTaskUseCase>(
      () => CompleteTaskUseCase(Get.find<StaffRepository>(), Get.find<PerformanceCalculator>()),
      fenix: true,
    );
    Get.lazyPut<EvaluateTaskUseCase>(
      () => EvaluateTaskUseCase(Get.find<StaffRepository>()),
      fenix: true,
    );
    Get.lazyPut<StaffController>(
      () => StaffController(
        Get.find<StaffRepository>(),
        Get.find<PerformanceCalculator>(),
        Get.find<CompleteTaskUseCase>(),
        Get.find<StartTaskUseCase>(),
        Get.find<EvaluateTaskUseCase>(),
      ),
      fenix: true,
    );
  }
}