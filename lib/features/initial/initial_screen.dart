import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/navigation_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_title_name.dart';
import '../../l10n/app_localizations.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../auth/cubit/auth_cubit/states.dart';
import '../auth/screens/lock_screen/lock_screen.dart';
import '../auth/screens/on_boarding_screen/on_boarding_screen.dart';
import '../auth/screens/sign_in/sign_in_screen.dart';
import '../home/home_screen.dart';

/// Splash screen. Decides between onboarding, sign-in, lock screen and home.
class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final bool onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    if (!onboardingCompleted) {
      NavigationService.pushReplacement(const OnboardingScreen());
    } else if (mounted) {
      context.read<AuthCubit>().checkSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthSuccess) {
          // Check whether biometrics are enabled before navigating.
          final biometricsEnabled = await SettingsService().loadBiometricPreference();
          if (biometricsEnabled) {
            NavigationService.pushReplacement(const LockScreen());
          } else {
            NavigationService.pushAndRemoveUntil(const HomeScreen());
          }
        } else if (state is AuthLoggedOut) {
          NavigationService.pushReplacement(const SignInScreen());
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 96)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack, duration: 600.ms),
              const SizedBox(height: AppSpacing.xxl),
              const AppTitleNameWidget(fontSize: 30).animate().fadeIn(delay: 200.ms, duration: 500.ms),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppLocalizations.of(context)!.authTagline,
                style: context.textStyles.bodyMedium?.copyWith(color: palette.textSecondary),
              ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
              const SizedBox(height: AppSpacing.huge),
              SizedBox(
                width: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: const LinearProgressIndicator(minHeight: 4),
                ),
              ).animate().fadeIn(delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}
