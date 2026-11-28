import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../data/models/bible_models.dart';
import '../data/plans/reading_plans.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';

class PlansScreen extends StatelessWidget {
  final VoidCallback onOpenReader;

  const PlansScreen({super.key, required this.onOpenReader});

  Future<void> _openCustomPlanBuilder(
    BuildContext context,
    BibleProvider bible,
    AppStrings s,
  ) async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CreateCustomPlanSheet(
        bible: bible,
        strings: s,
        onCreated: onOpenReader,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<BibleProvider>(
      builder: (context, bible, _) {
        final active = bible.activePlan;
        final others = bible.allPlans
            .where((p) => p.id != bible.activePlanId)
            .toList();
        final customOthers = others.where((p) => p.isCustom).toList();
        final builtInOthers = others.where((p) => !p.isCustom).toList();

        return AppPage(
          title: s.menuPlans,
          subtitle: s.readingPlansSubtitle,
          actions: [
            IconButton(
              tooltip: s.createPlanAction,
              icon: const Icon(LucideIcons.plus),
              onPressed: () => _openCustomPlanBuilder(context, bible, s),
            ),
          ],
          children: [
            AppSurface(
              emphasized: active == null,
              onTap: () => _openCustomPlanBuilder(context, bible, s),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.sparkles,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.createPlanAction,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Icon(
                    LucideIcons.plusCircle,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (active != null) ...[
              _ActivePlan(
                plan: active,
                day: bible.activePlanDay,
                completed: bible.planCompletedDays,
                progress: bible.planProgress,
                onOpenDay: (day) async {
                  HapticFeedback.selectionClick();
                  await bible.openPlanDay(day);
                  onOpenReader();
                },
                onComplete: (day) async {
                  HapticFeedback.lightImpact();
                  await bible.completePlanDay(day);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.doneBadge)),
                  );
                },
                onStop: () => _confirmStop(context, bible),
              ),
              const SizedBox(height: 28),
            ],
            if (customOthers.isNotEmpty) ...[
              AppSectionLabel(s.customPlansLabel),
              AppGroup(
                children: [
                  for (final plan in customOthers)
                    AppRow(
                      title: plan.title,
                      subtitle: plan.subtitle,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: s.deletePlanAction,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () => bible.deleteCustomPlan(plan.id),
                          ),
                          TextButton(
                            onPressed: () async {
                              HapticFeedback.selectionClick();
                              if (active != null) {
                                final ok = await _confirmSwitch(context);
                                if (!ok) return;
                              }
                              await bible.startPlan(plan.id);
                              await bible.openPlanDay(plan.days.first);
                              onOpenReader();
                            },
                            child: Text(s.startPlanAction),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            if (builtInOthers.isNotEmpty) ...[
              AppSectionLabel(
                  active == null ? s.choosePlanLabel : s.morePlansLabel),
              AppGroup(
                children: [
                  for (final plan in builtInOthers)
                    AppRow(
                      title: plan.title,
                      subtitle: '${plan.subtitle} · ${plan.length} ${s.daysWord}',
                      trailing: TextButton(
                        onPressed: () async {
                          HapticFeedback.selectionClick();
                          if (active != null) {
                            final ok = await _confirmSwitch(context);
                            if (!ok) return;
                          }
                          await bible.startPlan(plan.id);
                          await bible.openPlanDay(plan.days.first);
                          onOpenReader();
                        },
                        child: Text(s.startPlanAction),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Future<bool> _confirmSwitch(BuildContext context) async {
    final s = AppStrings.read(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.choosePlanLabel),
        content: Text(s.stopPlanAction),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.startPlanAction),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _confirmStop(BuildContext context, BibleProvider bible) async {
    final s = AppStrings.read(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.stopPlanAction),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.stopPlanAction),
          ),
        ],
      ),
    );
    if (result == true) await bible.clearPlan();
  }
}

class _CreateCustomPlanSheet extends StatefulWidget {
  final BibleProvider bible;
  final AppStrings strings;
  final VoidCallback onCreated;

  const _CreateCustomPlanSheet({
    required this.bible,
    required this.strings,
    required this.onCreated,
  });

  @override
  State<_CreateCustomPlanSheet> createState() => _CreateCustomPlanSheetState();
}

class _CreateCustomPlanSheetState extends State<_CreateCustomPlanSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final Set<String> _selectedIds = {};
  int _chaptersPerDay = 2;

  @override
  void initState() {
    super.initState();
    final books = widget.bible.books;
    // Default selection: Gospels if present, otherwise first 4 books.
    final gospels = books
        .where((b) => const {'MAT', 'MRK', 'LUK', 'JHN'}.contains(b.id))
        .map((b) => b.id)
        .toList();
    if (gospels.isNotEmpty) {
      _selectedIds.addAll(gospels);
    } else {
      _selectedIds.addAll(books.take(4).map((b) => b.id));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  List<Book> get _selectedBooks => widget.bible.books
      .where((b) => _selectedIds.contains(b.id))
      .toList();

  int get _totalChapters =>
      _selectedBooks.fold(0, (sum, b) => sum + b.chapterCount);

  int get _estimatedDays =>
      _totalChapters == 0 ? 0 : (_totalChapters / _chaptersPerDay).ceil();

  void _pickPreset(Iterable<Book> match) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIds
        ..clear()
        ..addAll(match.map((b) => b.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = widget.strings;
    final allBooks = widget.bible.books;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (_, controller) => Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.createPlanAction,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: s.planTitleLabel,
                        hintText: s.planTitleHint,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          s.chaptersPerDayLabel,
                          style: theme.textTheme.labelMedium,
                        ),
                        const Spacer(),
                        Text(
                          '$_totalChapters ${s.chaptersWord} · $_estimatedDays ${s.daysWord}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final pace in [1, 2, 3, 4, 5]) ...[
                          Expanded(
                            child: AppPill(
                              label: '$pace',
                              selected: _chaptersPerDay == pace,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _chaptersPerDay = pace);
                              },
                            ),
                          ),
                          if (pace != 5) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(s.selectBooksLabel, style: theme.textTheme.labelMedium),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          AppPill(
                            label: s.wholeBiblePreset,
                            onTap: () => _pickPreset(allBooks),
                          ),
                          const SizedBox(width: 8),
                          AppPill(
                            label: s.newCovenant,
                            onTap: () => _pickPreset(allBooks.where(
                                (b) => b.testament == Testament.newTestament)),
                          ),
                          const SizedBox(width: 8),
                          AppPill(
                            label: s.oldCovenant,
                            onTap: () => _pickPreset(allBooks.where(
                                (b) => b.testament == Testament.oldTestament)),
                          ),
                          const SizedBox(width: 8),
                          AppPill(
                            label: s.gospelsPreset,
                            onTap: () => _pickPreset(allBooks.where((b) =>
                                const {'MAT', 'MRK', 'LUK', 'JHN'}
                                    .contains(b.id))),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final b in allBooks)
                          FilterChip(
                            label: Text('${b.name} (${b.chapterCount})'),
                            selected: _selectedIds.contains(b.id),
                            onSelected: (sel) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (sel) {
                                  _selectedIds.add(b.id);
                                } else {
                                  _selectedIds.remove(b.id);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton(
                  onPressed: _selectedBooks.isEmpty
                      ? null
                      : () async {
                          final rawTitle = _titleCtrl.text.trim();
                          final fallbackTitle = _selectedBooks.length == 1
                              ? _selectedBooks.first.name
                              : '${_selectedBooks.first.name} → ${_selectedBooks.last.name}';
                          final nav = Navigator.of(context);
                          final plan = await widget.bible.createCustomPlan(
                            title: rawTitle.isEmpty ? fallbackTitle : rawTitle,
                            selectedBooks: _selectedBooks,
                            chaptersPerDay: _chaptersPerDay,
                            subtitleSuffix:
                                '${s.daysWord} · $_chaptersPerDay/${s.chaptersWord}',
                          );
                          if (plan.days.isNotEmpty) {
                            await widget.bible.openPlanDay(plan.days.first);
                          }
                          nav.pop();
                          widget.onCreated();
                        },
                  child: Text(s.createAndStartAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivePlan extends StatelessWidget {
  final ReadingPlan plan;
  final int day;
  final List<int> completed;
  final double progress;
  final ValueChanged<PlanDay> onOpenDay;
  final ValueChanged<int> onComplete;
  final VoidCallback onStop;

  const _ActivePlan({
    required this.plan,
    required this.day,
    required this.completed,
    required this.progress,
    required this.onOpenDay,
    required this.onComplete,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final current = plan.days.firstWhere(
      (d) => d.day == day,
      orElse: () => plan.days.first,
    );
    final doneToday = completed.contains(current.day);

    return AppSurface(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    plan.title,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: s.settings,
                  icon: Icon(
                    LucideIcons.moreHorizontal,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (_) => onStop(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'stop', child: Text(s.stopPlanAction)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current.title,
                  style: AppTheme.serif(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.planDayProgress(day, plan.length)} · ${completed.length}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => onOpenDay(current),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(s.readTodayAction, maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            doneToday ? null : () => onComplete(current.day),
                        icon: Icon(
                          doneToday ? LucideIcons.check : LucideIcons.checkCircle2,
                          size: 16,
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            doneToday ? s.doneBadge : s.markDoneAction,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 20),
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(s.allDaysLabel, style: theme.textTheme.bodyMedium),
              children: [
                for (final d in plan.days)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Icon(
                      completed.contains(d.day)
                          ? LucideIcons.checkCircle2
                          : LucideIcons.circle,
                      size: 18,
                      color: completed.contains(d.day)
                          ? scheme.primary
                          : scheme.outlineVariant,
                    ),
                    title: Text(d.title, style: theme.textTheme.bodyMedium),
                    trailing: Text(
                      '${d.day}',
                      style: theme.textTheme.bodySmall,
                    ),
                    onTap: () => onOpenDay(d),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
