import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/navigation_service.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../sign_up/sign_up_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _onOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    NavigationService.pushReplacement(const SignUpScreen());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = context.colors;
    final palette = context.palette;

    final pageDecoration = PageDecoration(
      titleTextStyle: context.textStyles.headlineMedium!,
      bodyTextStyle: context.textStyles.bodyLarge!.copyWith(color: palette.textSecondary),
      pageColor: Theme.of(context).scaffoldBackgroundColor,
      imagePadding: const EdgeInsets.fromLTRB(32, 48, 32, 16),
      titlePadding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 28),
      imageFlex: 3,
      bodyFlex: 2,
    );

    PageViewModel page(String title, String body, String asset) => PageViewModel(
          title: title,
          body: body,
          image: _Illustration(baseAssetName: asset),
          decoration: pageDecoration,
        );

    return Scaffold(
      body: SafeArea(
        child: IntroductionScreen(
          globalBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
          pages: [
            page(l10n.onboardingPage1Title, l10n.onboardingPage1Body, 'onboarding_secure'),
            page(l10n.onboardingPage2Title, l10n.onboardingPage2Body, 'onboarding_organize'),
            page(l10n.onboardingPage3Title, l10n.onboardingPage3Body, 'onboarding_access'),
            page(l10n.onboardingPage4Title, l10n.onboardingPage4Body, 'decoy'),
          ],
          onDone: _onOnboardingDone,
          showSkipButton: true,
          skip: Text(l10n.onboardingSkipButton,
              style: context.textStyles.labelLarge?.copyWith(color: palette.textSecondary)),
          next: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            child: Icon(
              Directionality.of(context) == TextDirection.rtl ? AppIcons.back : AppIcons.chevronEnd,
              color: scheme.onPrimary,
              size: 20,
            ),
          ),
          done: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(l10n.onboardingDoneButton,
                style: context.textStyles.labelLarge?.copyWith(color: scheme.onPrimary)),
          ),
          controlsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          dotsDecorator: DotsDecorator(
            size: const Size.square(8),
            activeSize: const Size(24, 8),
            activeColor: scheme.primary,
            color: scheme.outline,
            spacing: const EdgeInsets.symmetric(horizontal: 3),
            activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  final String baseAssetName;
  const _Illustration({required this.baseAssetName});

  @override
  Widget build(BuildContext context) {
    final suffix = context.isDark ? '_dark' : '_light';
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                context.colors.primary.withValues(alpha: 0.12),
                context.colors.primary.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        SvgPicture.asset('assets/svg/on_boarding/$baseAssetName$suffix.svg', width: 240),
      ],
    );
  }
}
