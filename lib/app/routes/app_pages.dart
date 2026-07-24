import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/features/home/presentation/bindings/home_binding.dart';
import 'package:phsar_note/features/home/presentation/pages/home_page.dart';
import 'package:phsar_note/features/onboarding/presentation/bindings/onboarding_binding.dart';
import 'package:phsar_note/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:phsar_note/features/splash/presentation/pages/splash_page.dart';

class AppPages {
  AppPages._();
  static const String initial = AppRoutes.splash;

  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
