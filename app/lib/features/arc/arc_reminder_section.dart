import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/notifications/vela_notifications.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/data/profile_repository.dart';
import 'arc_controller.dart';
import 'arc_labels.dart';
import 'arc_models.dart';
import 'arc_reminder_service.dart';

class ArcReminderSection extends ConsumerStatefulWidget {
  const ArcReminderSection({
    required this.arc,
    required this.eligibleAt,
    super.key,
  });

  final ReflectionArc arc;
  final DateTime eligibleAt;

  @override
  ConsumerState<ArcReminderSection> createState() => _ArcReminderSectionState();
}

class _ArcReminderSectionState extends ConsumerState<ArcReminderSection> {
  bool busy = false;
  String? error;

  Future<void> update(int? minutes) async {
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(arcStateProvider.notifier)
          .setReminder(widget.arc, minutes);
    } catch (e) {
      if (!mounted) return;
      error = switch (e) {
        NotificationPermissionDenied() => l.reminderDenied,
        _ => l.reminderError,
      };
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pick(int? minutes) async {
    final time = await showTimePicker(
      context: context,
      initialTime: minutes == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (mounted && time != null) await update(time.hour * 60 + time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final minutes = ArcReminderService.load(
      ref.watch(sharedPreferencesProvider),
      widget.arc.id,
    );
    final target = minutes == null
        ? null
        : arcReminderAt(widget.eligibleAt, widget.arc.timeZoneId, minutes);
    final now = DateTime.now();
    if (!(target ?? widget.eligibleAt).isAfter(now)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (target != null)
          Text(l.arcReminderAt(arcTimeLabel(l, widget.arc, target))),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: busy ? null : () => pick(minutes),
              icon: const Icon(Icons.notifications_outlined),
              label: Text(target == null ? l.arcRemindMe : l.arcChangeReminder),
            ),
            if (target != null)
              TextButton(
                onPressed: busy ? null : () => update(null),
                child: Text(l.arcCancelReminder),
              ),
          ],
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}
