import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/app/shell/main_shell_binding.dart';
import 'package:phsar_note/app/shell/main_shell_page.dart';
import 'package:phsar_note/features/onboarding/presentation/bindings/onboarding_binding.dart';
import 'package:phsar_note/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:phsar_note/features/markets/presentation/bindings/market_details_binding.dart';
import 'package:phsar_note/features/markets/presentation/pages/market_details_page.dart';
import 'package:phsar_note/features/prices/presentation/bindings/add_price_binding.dart';
import 'package:phsar_note/features/prices/presentation/pages/add_price_page.dart';
import 'package:phsar_note/features/products/presentation/bindings/add_product_binding.dart';
import 'package:phsar_note/features/products/presentation/bindings/product_details_binding.dart';
import 'package:phsar_note/features/products/presentation/pages/add_product_page.dart';
import 'package:phsar_note/features/products/presentation/pages/product_details_page.dart';
import 'package:phsar_note/features/splash/presentation/pages/splash_page.dart';
import 'package:phsar_note/features/settings/presentation/bindings/about_binding.dart';
import 'package:phsar_note/features/settings/presentation/pages/about_page.dart';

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
      page: () => const MainShellPage(),
      binding: MainShellBinding(),
    ),
    GetPage(
      name: AppRoutes.addPrice,
      page: () => const AddPricePage(),
      binding: AddPriceBinding(),
    ),
    GetPage(
      name: AppRoutes.addProduct,
      page: () => const AddProductPage(),
      binding: AddProductBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetails,
      page: () => const ProductDetailsPage(),
      binding: ProductDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.marketDetails,
      page: () => const MarketDetailsPage(),
      binding: MarketDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.about,
      page: () => const AboutPage(),
      binding: AboutBinding(),
    ),
  ];
}
