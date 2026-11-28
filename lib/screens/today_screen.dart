import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/utils/verse_text.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';
import '../widgets/verse_card_creator.dart';
import 'reminders_screen.dart';

class TodayScreen extends StatelessWidget {
  final VoidCallback onOpenReader;

  const TodayScreen({super.key, required this.onOpenReader});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final now = DateTime.now();

    return Consumer<BibleProvider>(
      builder: (context, bible, _) {
        final daily = bible.dailyVerse;
        final plan = bible.activePlan;
        final family = bible.familyMode;

        final streakNote = bible.streak > 1
            ? '${bible.streak} · ${s.readTodayComplete}'
            : bible.readToday
                ? s.readTodayComplete
                : null;

        return AppPage(
          title: s.greeting(now),
          subtitle: [s.formatDate(now), ?streakNote].join('  ·  '),
          children: [
            AppSurface(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.verseOfTheDay, style: theme.textTheme.labelMedium),
                  const SizedBox(height: 14),
                  if (daily == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14, right: 8),
                      child: Text(
                        s.dailyVersePlaceholder,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppQuote(
                        text: cleanVerseText(daily.text),
                        reference:
                            '${daily.reference} · ${bible.getVersionName(bible.currentTranslation)}',
                        fontSize: family ? 22 : 19,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton(
                          tooltip: s.copy,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(LucideIcons.copy, size: 18),
                          color: theme.colorScheme.onSurfaceVariant,
                          onPressed: () async {
                            HapticFeedback.selectionClick();
                            await Clipboard.setData(
                              ClipboardData(text: bible.formatVerseCopy(daily)),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.verseCopied)),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: s.storyStudioTitle,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(LucideIcons.sparkles, size: 18),
                          color: theme.colorScheme.primary,
                          onPressed: () => VerseCardCreator.show(
                            context,
                            daily,
                            shareText: bible.formatVerseCopy(daily),
                            isDailyVerse: true,
                          ),
                        ),
                        IconButton(
                          tooltip: s.share,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(LucideIcons.share2, size: 18),
                          color: theme.colorScheme.onSurfaceVariant,
                          onPressed: () => VerseCardCreator.show(
                            context,
                            daily,
                            shareText: bible.formatVerseCopy(daily),
                            isDailyVerse: true,
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: () async {
                                await bible.openDailyVerse();
                                onOpenReader();
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(s.readChapter, maxLines: 1),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),
            AppSectionLabel(s.pickUpWhereLeft),
            AppGroup(
              children: [
                AppRow(
                  icon: LucideIcons.bookOpen,
                  title: bible.continueLabel ?? s.startReadingLabel,
                  subtitle: bible.currentVersion?.fullname,
                  showChevron: true,
                  onTap: () async {
                    await bible.continueReading();
                    onOpenReader();
                  },
                ),
                if (plan != null)
                  AppRow(
                    icon: LucideIcons.calendarCheck,
                    title: plan.title,
                    subtitle: s.planDayProgress(bible.activePlanDay, plan.length),
                    trailing: Text(
                      '${(bible.planProgress * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    showChevron: true,
                    onTap: () async {
                      final day = plan.days.firstWhere(
                        (d) => d.day == bible.activePlanDay,
                        orElse: () => plan.days.first,
                      );
                      await bible.openPlanDay(day);
                      onOpenReader();
                    },
                  ),
                if (bible.reminderEnabled && !bible.readToday)
                  AppRow(
                    icon: LucideIcons.bellRing,
                    title: s.reminderSetFor(_time(bible.reminderHour, bible.reminderMinute)),
                    showChevron: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RemindersScreen()),
                    ),
                  ),
              ],
            ),
            if (bible.history.isNotEmpty) ...[
              const SizedBox(height: 28),
              AppSectionLabel(s.recentlyRead),
              AppGroup(
                children: [
                  for (final row in bible.history.take(5))
                    AppRow(
                      title: '${row['book_name'] ?? ''} ${row['chapter'] ?? ''}',
                      subtitle: bible.getVersionName(row['translation'] as String? ?? ''),
                      showChevron: true,
                      onTap: () async {
                        final translation = row['translation'] as String? ?? '';
                        if (translation.isNotEmpty &&
                            translation != bible.currentTranslation &&
                            bible.downloadedVersions
                                .any((v) => v.id == translation)) {
                          await bible.setTranslation(translation);
                        }
                        await bible.loadChapter(
                          row['book_id'] as String? ?? '',
                          row['chapter'] as int? ?? 1,
                        );
                        onOpenReader();
                      },
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  String _time(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
