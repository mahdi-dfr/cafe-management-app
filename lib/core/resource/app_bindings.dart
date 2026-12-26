import 'package:cafe_app/feature/home/presenation/controller/inventory_controller.dart';
import 'package:cafe_app/feature/home/presenation/controller/personnel_controller.dart';
import 'package:cafe_app/feature/menu/presentation/controller/charter_controller.dart';
import 'package:cafe_app/feature/profile/presenation/controller/login_controller.dart';
import 'package:cafe_app/feature/staff/data/mock_staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:cafe_app/feature/staff/domain/staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/use_cases.dart';
import 'package:cafe_app/feature/staff/presentation/staff_controller.dart';
import 'package:get/get.dart';

import '../../feature/home/presenation/controller/cafe_menu_controller.dart';
import '../../feature/home/presenation/controller/home_controller.dart';
import '../../feature/home/presenation/controller/order_controller.dart';

class AppBindings extends Bindings{
  @override
  void dependencies() {
    Get.put(HomeController());
    Get.put(LoginController());
    Get.lazyPut(()=> PersonnelModificationController(), fenix: true);
    Get.lazyPut(()=> InventoryController(), fenix: true);
    Get.lazyPut(()=> CharterController(), fenix: true);
    Get.lazyPut(()=> CafeMenuController(), fenix: true);
    Get.lazyPut(()=> OrderController(), fenix: true);
    Get.lazyPut<StaffRepository>(() => MockStaffRepository(), fenix: true);
    Get.lazyPut<PerformanceCalculator>(() => const PerformanceCalculator(), fenix: true);
    Get.lazyPut<CompleteTaskUseCase>(
      () => CompleteTaskUseCase(Get.find<StaffRepository>(), Get.find<PerformanceCalculator>()),
      fenix: true,
    );
    Get.lazyPut<StaffController>(
      () => StaffController(
        Get.find<StaffRepository>(),
        Get.find<PerformanceCalculator>(),
        Get.find<CompleteTaskUseCase>(),
      ),
      fenix: true,
    );
  }

}