import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:secure_accounts/core/widgets/app_title_name.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/service_avatar.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.huge),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: BrandMark(size: 96)),
                const SizedBox(height: AppSpacing.lg),
                const Center(child: AppTitleNameWidget(fontSize: 30)),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      l10n.aboutScreenVersion,
                      style: context.textStyles.labelMedium?.copyWith(color: context.colors.onPrimaryContainer),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppCard(
                  child: Text(
                    l10n.aboutScreenDescription,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(color: palette.textSecondary, height: 1.6),
                  ),
                ),
                SectionHeader(title: l10n.aboutScreenContactTitle),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ContactTile(
                        icon: AppIcons.email,
                        color: palette.info,
                        title: l10n.aboutScreenContactEmail,
                        subtitle: "mohammednourshkeir@gmail.com",
                        onTap: () => _launchURL("mailto:mohammednourshkeir@gmail.com"),
                      ),
                      const Divider(indent: 66),
                      _ContactTile(
                        icon: AppIcons.facebook,
                        color: const Color(0xFF1877F2),
                        title: l10n.aboutScreenContactFacebook,
                        subtitle: "Mohammad Nour Shkeir",
                        onTap: () => _launchURL("https://www.facebook.com/mhdnourshkeir"),
                      ),
                      const Divider(indent: 66),
                      _ContactTile(
                        icon: AppIcons.whatsapp,
                        color: const Color(0xFF25D366),
                        title: l10n.aboutScreenContactWhatsApp,
                        subtitle: "+963 962 762 819",
                        onTap: () => _launchURL("https://wa.me/963962762819"),
                      ),
                    ],
                  ),
                ),
              ].animate(interval: 60.ms).fadeIn(duration: AppDurations.slow).slideY(begin: 0.08),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, 14, AppSpacing.md, 14),
        child: Row(
          children: [
            IconBadge(icon: icon, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.textStyles.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: context.textStyles.bodySmall, maxLines: 2, textDirection: TextDirection.ltr),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl ? AppIcons.back : AppIcons.chevronEnd,
              size: 16,
              color: context.palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
