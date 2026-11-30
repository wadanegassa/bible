import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../widgets/app_surface.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const packageId = 'liq.holybible.app';
  static const supportEmail = 'promisehispeace@gmail.com';
  static const effectiveDate = 'November 29, 2026';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    return AppPage(
      title: s.privacyPolicyTitle,
      subtitle: s.privacyPolicySubtitle,
      children: [
        AppSurface(
          emphasized: true,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  s.privacyBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.privacyLead,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(label: s.metaPackageLabel, value: packageId),
                  _MetaChip(label: s.metaDeveloperLabel, value: 'LIQ'),
                  _MetaChip(label: s.metaUpdatedLabel, value: effectiveDate),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _PromiseTile(
                icon: LucideIcons.userX,
                title: s.privacyPillNoAccount,
                body: s.privacyPillNoAccountBody,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PromiseTile(
                icon: LucideIcons.shieldOff,
                title: s.privacyPillNoTrackers,
                body: s.privacyPillNoTrackersBody,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _PromiseTile(
          icon: LucideIcons.smartphone,
          title: s.privacyPillLocalOnly,
          body: s.privacyPillLocalOnlyBody,
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.privacySectionsLabel),
        AppGroup(
          children: [
            for (final section in _sections(s))
              _PolicySectionTile(section: section),
          ],
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.privacyContactLabel),
        AppSurface(
          child: Row(
            children: [
              Icon(LucideIcons.mail, size: 18, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIQ — Holy Bible Support',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      supportEmail,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  HapticFeedback.selectionClick();
                  await Clipboard.setData(
                    const ClipboardData(text: supportEmail),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.emailCopied)),
                  );
                },
                child: Text(s.copy),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          s.privacyFooterNote,
          style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
        ),
      ],
    );
  }

  List<_PolicySection> _sections(AppStrings s) {
    return [
      _PolicySection(
        number: '1',
        title: s.privacyS1Title,
        body: s.privacyS1Body,
      ),
      _PolicySection(
        number: '2',
        title: s.privacyS2Title,
        body: s.privacyS2Body,
        bullets: [
          s.privacyS2B1,
          s.privacyS2B2,
          s.privacyS2B3,
          s.privacyS2B4,
        ],
      ),
      _PolicySection(
        number: '3',
        title: s.privacyS3Title,
        body: s.privacyS3Body,
        bullets: [
          s.privacyS3B1,
          s.privacyS3B2,
          s.privacyS3B3,
          s.privacyS3B4,
        ],
      ),
      _PolicySection(
        number: '4',
        title: s.privacyS4Title,
        body: s.privacyS4Body,
      ),
      _PolicySection(
        number: '5',
        title: s.privacyS5Title,
        body: s.privacyS5Body,
      ),
      _PolicySection(
        number: '6',
        title: s.privacyS6Title,
        body: s.privacyS6Body,
      ),
      _PolicySection(
        number: '7',
        title: s.privacyS7Title,
        body: s.privacyS7Body,
      ),
      _PolicySection(
        number: '8',
        title: s.privacyS8Title,
        body: s.privacyS8Body,
      ),
    ];
  }
}

class _PolicySection {
  final String number;
  final String title;
  final String body;
  final List<String> bullets;

  const _PolicySection({
    required this.number,
    required this.title,
    required this.body,
    this.bullets = const [],
  });
}

class _MetaChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetaChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text.rich(
        TextSpan(
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          children: [
            TextSpan(
              text: '$label · ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _PromiseTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _PromiseTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppSurface(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: 10),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _PolicySectionTile extends StatelessWidget {
  final _PolicySection section;

  const _PolicySectionTile({required this.section});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        leading: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            section.number,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        title: Text(
          section.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              section.body,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ),
          if (section.bullets.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final bullet in section.bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Icon(
                        LucideIcons.circle,
                        size: 6,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bullet,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
