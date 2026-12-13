import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'native_credentials.dart';

import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import 'account_service.dart';
import 'account_otp.dart';
import 'account_otp_dialog.dart';

// Navigation, Arc drafts, and file repositories all belong to the signed-in identity.
void _reloadAccount(ProviderContainer container) {
  for (final entry in container.allProviders().toList()) {
    container.invalidate(entry.provider);
  }
}

class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key, this.authOnly = false});
  final bool authOnly;
  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  bool busy = false;
  String? error;

  Future<bool> confirmSwitch() async {
    if (!mounted) return false;
    final l = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(l.switchAccount),
            content: Text(l.switchNotice),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l.keepAccount),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(l.switchAccount),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> changeAccount(
    Future<void> Function(AccountService) action,
  ) async {
    final l = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(accountServiceProvider);
    final original = service.client?.auth.currentUser?.id;
    final recovering = service.needsHydration;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action(service);
    } catch (e) {
      if (mounted && !authorizationCancelled(e)) {
        setState(() => error = l.authFailed);
      }
    } finally {
      if (mounted) setState(() => busy = false);
      if (original != service.client?.auth.currentUser?.id ||
          recovering && !service.needsHydration) {
        _reloadAccount(container);
      }
    }
  }

  Future<void> openOtp(AccountOtpChannel channel, {required bool bind}) async {
    final service = ref.read(accountServiceProvider);
    final owner = service.client?.auth.currentUser?.id;
    if (owner == null || (!bind && !await confirmSwitch()) || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AccountOtpDialog(
        service: service,
        channel: channel,
        bind: bind,
        owner: owner,
      ),
    );
    if (owner != service.client?.auth.currentUser?.id) {
      _reloadAccount(container);
    } else if (mounted) {
      setState(() {});
    }
  }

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
      _reloadAccount(container);
    } on AppleDeletionRequiresIos {
      if (mounted) setState(() => error = l.appleDeleteRequiresIos);
    } catch (e) {
      if (mounted && !authorizationCancelled(e)) {
        setState(
          () => error = AccountService.hasPendingCleanup(service.prefs)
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
    final service = ref.watch(accountServiceProvider);
    final user = service.client?.auth.currentUser;
    final linked = service.providers;
    final guest = user == null || user.isAnonymous;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.authOnly)
          Text(l.accountSection, style: theme.textTheme.titleLarge),
        if (!widget.authOnly || service.client != null)
          Text(
            guest
                ? l.guestAccount
                : [
                    if (linked.contains('apple')) 'Apple',
                    if (linked.contains('google')) 'Google',
                    if (user.email?.isNotEmpty == true) user.email!,
                    if (user.phone?.isNotEmpty == true)
                      '+${user.phone!.replaceFirst(RegExp(r'^\+'), '')}',
                  ].join(' · '),
          ),
        if (service.needsHydration) ...[
          Text(l.hydrationNotice),
          OutlinedButton(
            onPressed: busy
                ? null
                : () => changeAccount((s) => s.hydrateAccount()),
            child: Text(l.retryJournal),
          ),
        ] else if (service.client != null) ...[
          for (final provider in [
            if (Platform.isIOS && !linked.contains('apple'))
              OAuthProvider.apple,
            if (!linked.contains('google')) OAuthProvider.google,
          ])
            OutlinedButton(
              onPressed: busy
                  ? null
                  : () => changeAccount(
                      (s) => s.connect(provider, confirmSwitch),
                    ),
              child: Text(
                provider == OAuthProvider.apple
                    ? l.appleSignIn
                    : l.googleSignIn,
              ),
            ),
          for (final channel in AccountOtpChannel.values)
            if (channel.enabled && user != null) ...[
              if (channel.contact(user)?.isNotEmpty != true)
                OutlinedButton(
                  onPressed: busy ? null : () => openOtp(channel, bind: true),
                  child: Text(
                    channel == AccountOtpChannel.email
                        ? l.otpBindEmail
                        : l.otpBindPhone,
                  ),
                ),
              OutlinedButton(
                onPressed: busy ? null : () => openOtp(channel, bind: false),
                child: Text(
                  channel == AccountOtpChannel.email
                      ? l.otpEmailLogin
                      : l.otpPhoneLogin,
                ),
              ),
            ],
        ],
        if (!guest)
          TextButton(
            onPressed: busy ? null : () => changeAccount((s) => s.signOut()),
            child: Text(l.signOut),
          ),
        if (!widget.authOnly) ...[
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
        ],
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
