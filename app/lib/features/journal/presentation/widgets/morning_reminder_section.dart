import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/notifications/vela_notifications.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/morning_reminder_service.dart';
import '../journal_controller.dart';

class MorningReminderSection extends ConsumerStatefulWidget {
  const MorningReminderSection({super.key});
  @override
  ConsumerState<MorningReminderSection> createState() => _ReminderState();
}

class _ReminderState extends ConsumerState<MorningReminderSection> {
  bool busy = false;
  String? error;
  Future<void> update(MorningReminderSettings settings) async {
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref.read(morningReminderProvider.notifier).update(settings, l);
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is NotificationPermissionDenied
              ? l.reminderDenied
              : l.reminderError,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(morningReminderProvider);
    final l = AppLocalizations.of(context);
    final time = TimeOfDay(hour: settings.hour, minute: settings.minute);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.reminderHeading),
          value: settings.enabled,
          onChanged: busy
              ? null
              : (enabled) => update(
                  MorningReminderSettings(
                    enabled: enabled,
                    hour: time.hour,
                    minute: time.minute,
                  ),
                ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.reminderTime),
          subtitle: Text(time.format(context)),
          onTap: busy
              ? null
              : () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (picked != null && mounted) {
                    await update(
                      MorningReminderSettings(
                        enabled: settings.enabled,
                        hour: picked.hour,
                        minute: picked.minute,
                      ),
                    );
                  }
                },
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
