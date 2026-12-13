import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'account_otp.dart';
import 'account_service.dart';

class AccountOtpDialog extends StatefulWidget {
  const AccountOtpDialog({
    super.key,
    required this.service,
    required this.channel,
    required this.bind,
    required this.owner,
  });

  final AccountService service;
  final AccountOtpChannel channel;
  final bool bind;
  final String owner;

  @override
  State<AccountOtpDialog> createState() => _AccountOtpDialogState();
}

class _AccountOtpDialogState extends State<AccountOtpDialog> {
  final field = TextEditingController();
  String? contact;
  String? error;
  bool busy = false;

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    final l = AppLocalizations.of(context);
    final value = field.text.trim();
    final target = contact ?? widget.channel.normalize(value);
    if (target == null ||
        (contact != null && !RegExp(r'^[0-9]{6}$').hasMatch(value))) {
      setState(() => error = l.otpInvalid);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (contact == null) {
        await widget.service.requestOtp(
          widget.channel,
          target,
          bind: widget.bind,
          owner: widget.owner,
        );
        if (!mounted) return;
        field.clear();
        setState(() => contact = target);
      } else {
        await widget.service.confirmOtp(
          widget.channel,
          target,
          value,
          bind: widget.bind,
          owner: widget.owner,
        );
        if (mounted) Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) return;
      if (widget.service.needsHydration) {
        Navigator.pop(context);
      } else {
        setState(
          () => error = contact == null ? l.otpSendFailed : l.otpVerifyFailed,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final waitingForCode = contact != null;
    final email = widget.channel == AccountOtpChannel.email;
    final title = widget.bind
        ? (email ? l.otpBindEmail : l.otpBindPhone)
        : (email ? l.otpEmailLogin : l.otpPhoneLogin);
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (waitingForCode) Text(contact!),
            TextField(
              key: ValueKey(waitingForCode),
              controller: field,
              enabled: !busy,
              autofocus: true,
              autocorrect: false,
              keyboardType: waitingForCode
                  ? TextInputType.number
                  : email
                  ? TextInputType.emailAddress
                  : TextInputType.phone,
              autofillHints: [if (waitingForCode) AutofillHints.oneTimeCode],
              inputFormatters: waitingForCode
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ]
                  : null,
              decoration: InputDecoration(
                labelText: waitingForCode
                    ? l.otpCode
                    : email
                    ? l.otpEmail
                    : l.otpPhone,
                errorText: error,
                errorMaxLines: 3,
              ),
              onSubmitted: busy ? null : (_) => submit(),
            ),
            if (busy) const LinearProgressIndicator(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: busy
                ? null
                : () {
                    if (!waitingForCode) {
                      Navigator.pop(context);
                      return;
                    }
                    field.clear();
                    setState(() {
                      contact = null;
                      error = null;
                    });
                  },
            child: Text(
              waitingForCode
                  ? l.otpBack
                  : MaterialLocalizations.of(context).cancelButtonLabel,
            ),
          ),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(waitingForCode ? l.otpVerify : l.otpSend),
          ),
        ],
      ),
    );
  }
}
