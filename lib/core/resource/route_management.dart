import 'package:get/get.dart';

import '../../feature/history/presenation/transaction_detail_screen.dart';
import '../../feature/menu/presentation/screens/menu_screen.dart';
import '../../feature/menu/presentation/screens/notification_screen.dart';
import '../../feature/profile/presenation/access_denied_screen.dart';
import '../../feature/profile/presenation/login_screen.dart';
import '../../feature/staff/presentation/barista_responsibilities_screen.dart';
import '../../feature/staff/presentation/responsibility_config_screen.dart';
import '../../screens/main_navigation.dart';
import '../../screens/splash_screen.dart';

class RouteManagement {
  RouteManagement._();

  static const String splashScreen = '/';
  static const String mainNavigation = '/main';
  static const String transactionDetail = '/transaction-detail';
  static const String menu = '/menu';
  static const String login = '/login';
  static const String notification = '/notification';
  static const String baristaResponsibilities = '/barista-responsibilities';
  static const String accessDenied = '/access-denied';
  static const String responsibilityConfig = '/responsibility-config';

  static final List<GetPage> routes = [
    GetPage(name: splashScreen, page: () => const SplashScreen()),
    GetPage(name: mainNavigation, page: () => MainNavigation()),
    GetPage(name: menu, page: () => const MenuScreen()),
    GetPage(name: login, page: () =>  LoginScreen()),
    GetPage(name: notification, page: () => const NotificationScreen()),
    GetPage(name: baristaResponsibilities, page: () => const BaristaResponsibilitiesScreen()),
    GetPage(name: accessDenied, page: () => const AccessDeniedScreen()),
    GetPage(name: responsibilityConfig, page: () => const ResponsibilityConfigScreen()),
    GetPage(
      name: transactionDetail,
      page: () {
        final args = Get.arguments;
        return TransactionDetailScreen(transaction: args);
      },
    ),
  ];
}
