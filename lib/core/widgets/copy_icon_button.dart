import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

/// An icon button that runs [onCopy] and briefly turns into a check mark to
/// confirm the copy.
class CopyIconButton extends StatefulWidget {
  /// Performs the copy. Return `false` when nothing was copied (for example
  /// the user cancelled an unlock prompt), so no confirmation is shown.
  final Future<bool> Function() onCopy;
  final String? tooltip;
  final double size;

  const CopyIconButton({
    super.key,
    required this.onCopy,
    this.tooltip,
    this.size = 20,
  });

  @override
  State<CopyIconButton> createState() => _CopyIconButtonState();
}

class _CopyIconButtonState extends State<CopyIconButton> {
  bool _copied = false;
  Timer? _resetTimer;

  Future<void> _handleTap() async {
    final ok = await widget.onCopy();
    if (!ok || !mounted) return;
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: widget.tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: _handleTap,
      icon: AnimatedSwitcher(
        duration: AppDurations.medium,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: _copied
            ? Icon(AppIcons.check,
                key: const ValueKey('done'),
                size: widget.size,
                color: context.palette.success)
            : Icon(AppIcons.copy, key: const ValueKey('copy'), size: widget.size),
      ),
    );
  }
}
