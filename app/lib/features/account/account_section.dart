import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import 'account_service.dart';

class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});
  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  bool busy = false;
  String? error;

  Future<void> export(BuildContext anchor) async {
    final l = AppLocalizations.of(context);
    final box = anchor.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() {
      busy = true;
      error = null;
    });
    Directory? temp;
    try {
      final data = await ref.read(accountServiceProvider).exportData();
      final file = data.file;
      temp = file.parent;
      if (!mounted) return;
      if (!data.cloudIncluded &&
          ref.read(accountServiceProvider).client != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.localExportNotice)));
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (mounted) setState(() => error = l.exportFailed);
    } finally {
      await temp?.delete(recursive: true);
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> delete() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(l.deleteConfirmTitle),
        content: Text(l.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.keepAccount),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialog).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.deletePermanently),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(accountServiceProvider);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await service.deleteAccount();
      // Rebuild navigation and all user-scoped caches from the empty local store.
      for (final entry in container.allProviders().toList()) {
        container.invalidate(entry.provider);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              service.prefs.getBool(AccountService.pendingCleanup) == true
              ? l.cleanupFailed
              : l.accountDeleteFailed,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.accountSection, style: theme.textTheme.titleLarge),
        ListTile(
          title: Text(l.aboutTitle),
          onTap: busy ? null : () => context.push('/about'),
        ),
        Builder(
          builder: (anchor) => ListTile(
            title: Text(l.exportAccount),
            onTap: busy ? null : () => export(anchor),
          ),
        ),
        ListTile(
          title: Text(
            l.deleteAccount,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          onTap: busy ? null : delete,
        ),
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }
}
