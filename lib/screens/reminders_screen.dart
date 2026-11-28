import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/reminder_service.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    final bible = context.read<BibleProvider>();
    _messageController = TextEditingController(text: bible.reminderMessage);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _toggleReminder(
    BuildContext context,
    BibleProvider bible,
    bool enabled,
  ) async {
    final ok = await bible.setReminder(enabled: enabled);
    if (!ok && context.mounted) {
      final s = AppStrings.read(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.allowNotificationsMsg)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final bible = context.watch<BibleProvider>();

    final timeLabel = TimeOfDay(
      hour: bible.reminderHour,
      minute: bible.reminderMinute,
    ).format(context);

    return AppPage(
      title: s.menuReminders,
      subtitle: s.remindersSubtitle,
      children: [
        AppSurface(
          emphasized: bible.readToday,
          child: Row(
            children: [
              Icon(
                bible.readToday ? LucideIcons.flame : LucideIcons.bookOpen,
                size: 24,
                color: scheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bible.streak > 1
                          ? s.streakDaysLabel(bible.streak)
                          : (bible.readToday
                              ? s.youReadTodayLabel
                              : s.readyToReadLabel),
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bible.reminderEnabled
                          ? s.dailyReminderScheduled(timeLabel)
                          : s.dailyReminderOffLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppSectionLabel(s.scheduleLabel),
        AppGroup(
          children: [
            AppRow(
              icon: LucideIcons.bellRing,
              title: s.dailyReminderLabel,
              subtitle: s.remindersSubtitle,
              onTap: () => _toggleReminder(context, bible, !bible.reminderEnabled),
              trailing: Switch(
                value: bible.reminderEnabled,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  _toggleReminder(context, bible, v);
                },
              ),
            ),
            AppRow(
              icon: LucideIcons.clock,
              title: s.reminderTimeLabel,
              trailing: Text(
                timeLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: bible.reminderHour,
                    minute: bible.reminderMinute,
                  ),
                );
                if (picked == null) return;
                final ok = await bible.setReminder(
                  enabled: true,
                  hour: picked.hour,
                  minute: picked.minute,
                );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.allowNotificationsMsg)),
                  );
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        AppSectionLabel(s.reminderMsgLabel),
        AppSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _messageController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: s.reminderDefaultHint,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        HapticFeedback.selectionClick();
                        final granted =
                            await ReminderService.instance.requestPermissions();
                        if (!granted) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.notificationNotGrantedMsg)),
                          );
                          return;
                        }
                        await ReminderService.instance.showTestNotification(
                          body: _messageController.text.trim().isEmpty
                              ? bible.reminderMessage
                              : _messageController.text.trim(),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.testReminderSentMsg)),
                        );
                      },
                      icon: const Icon(LucideIcons.send, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.testAction, maxLines: 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        HapticFeedback.selectionClick();
                        await bible.setReminder(
                          enabled: bible.reminderEnabled,
                          message: _messageController.text,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.reminderSavedMsg)),
                        );
                      },
                      icon: const Icon(LucideIcons.check, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.save, maxLines: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
