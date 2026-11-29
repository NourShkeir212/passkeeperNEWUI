import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/cubit/auth_cubit/cubit.dart';
import '../services/session_manager.dart';
import '../services/settings_service.dart';

/// Auto-lock: locks the vault once the app has been in the background longer
/// than the user's auto-lock setting.
///
/// Android may suspend Dart timers while the app is in the background, so the
/// elapsed time is also checked when the app resumes.
class AppLifecycleObserver extends StatefulWidget {
  final Widget child;
  const AppLifecycleObserver({super.key, required this.child});

  @override
  State<AppLifecycleObserver> createState() => _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends State<AppLifecycleObserver> with WidgetsBindingObserver {
  Timer? _lockTimer;
  DateTime? _pausedAt;
  Duration? _lockAfter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockTimer?.cancel();
    super.dispose();
  }

  bool get _vaultIsOpen => SessionManager.currentVaultUserId != null;

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    final authCubit = context.read<AuthCubit>();

    switch (state) {
      case AppLifecycleState.resumed:
        _lockTimer?.cancel();
        final pausedAt = _pausedAt;
        final lockAfter = _lockAfter;
        _pausedAt = null;
        if (pausedAt != null &&
            lockAfter != null &&
            _vaultIsOpen &&
            DateTime.now().difference(pausedAt) >= lockAfter) {
          authCubit.lock();
        }
      case AppLifecycleState.paused:
        if (!_vaultIsOpen || _pausedAt != null) return;
        _pausedAt = DateTime.now();
        final minutes = await SettingsService().loadAutoLockTime();
        _lockAfter = Duration(minutes: minutes);
        _lockTimer?.cancel();
        _lockTimer = Timer(_lockAfter!, () {
          if (_vaultIsOpen) authCubit.lock();
        });
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
