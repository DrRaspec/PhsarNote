import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => SplashPageState();
}

class SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _fallbackTimer;

  final onboardingRepository = Get.find<OnboardingRepository>();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_onAnimationStatusChanged);
    _fallbackTimer = Timer(const Duration(seconds: 10), _navigateToNextPage);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeStatusListener(_onAnimationStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _navigateToNextPage();
    }
  }

  void _navigateToNextPage() async {
    if (!mounted) return;

    _fallbackTimer?.cancel();
    final hasCompletedOnboarding = await onboardingRepository.isCompleted();
    if (hasCompletedOnboarding) {
      Get.offNamed(AppRoutes.home);
    } else {
      Get.offNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Assets.animations.lotties.phsarNoteSplashAnimation.lottie(
          controller: _controller,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.checklist_rounded,
              size: 96,
              color: AppColors.primary,
            );
          },
          onLoaded: (composition) {
            _controller
              ..duration = composition.duration
              ..forward();
          },
        ),
      ),
    );
  }
}
