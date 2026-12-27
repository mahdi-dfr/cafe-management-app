import 'package:cafe_app/core/constants/app_colors.dart';
import 'package:cafe_app/feature/staff/data/mock_staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:cafe_app/feature/staff/domain/staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/use_cases.dart';
import 'package:cafe_app/feature/staff/presentation/barista_responsibilities_screen.dart';
import 'package:cafe_app/feature/staff/presentation/staff_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.reset();
    final repo = MockStaffRepository();
    final calculator = const PerformanceCalculator();
    final startUseCase = StartTaskUseCase(repo);
    final completeUseCase = CompleteTaskUseCase(repo, calculator);
    final evaluateUseCase = EvaluateTaskUseCase(repo);

    Get.put<StaffRepository>(repo);
    Get.put<PerformanceCalculator>(calculator);
    Get.put<StartTaskUseCase>(startUseCase);
    Get.put<CompleteTaskUseCase>(completeUseCase);
    Get.put<EvaluateTaskUseCase>(evaluateUseCase);

    Get.put<StaffController>(
      StaffController(repo, calculator, completeUseCase, startUseCase, evaluateUseCase),
    );
  });

  tearDown(() {
    Get.reset();
  });

  Widget buildTestableWidget(Widget child) {
    return GetMaterialApp(
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundColor,
      ),
      home: child,
    );
  }

  testWidgets('BaristaResponsibilitiesScreen renders progress header and responsibilities', (tester) async {
    await tester.pumpWidget(buildTestableWidget(const BaristaResponsibilitiesScreen(baristaId: '2')));
    await tester.pumpAndSettle();

    expect(find.text('مسئولیت‌های روزانه'), findsOneWidget);
    expect(find.text('برنامه امروز شما'), findsOneWidget);
    expect(find.text('جارو و نظافت کافه'), findsOneWidget);
    expect(find.text('روشن کردن سیستم موسیقی'), findsOneWidget);
  });
}
