import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/account/account_otp.dart';
import 'package:vela/features/account/account_service.dart';
import 'package:vela/features/journal/data/journal_repository.dart';
import 'package:vela/features/journal/domain/journal_entry.dart';

import '../test/onboarding_test_support.dart';

Future<String> emailCode(
  Uri mail,
  String address,
  String subjectFragment,
) async {
  final http = HttpClient();
  Future<Map<String, dynamic>> read(Uri uri) async {
    final response = await (await http.getUrl(uri)).close();
    if (response.statusCode != 200) {
      throw StateError('Local mail API unavailable');
    }
    return jsonDecode(await response.transform(utf8.decoder).join())
        as Map<String, dynamic>;
  }

  try {
    for (var attempt = 0; attempt < 24; attempt++) {
      final search = await read(
        mail.replace(
          path: '/api/v1/search',
          queryParameters: {'query': 'to:$address'},
        ),
      );
      for (final summary in (search['messages'] as List? ?? [])) {
        if (!(summary['Subject'] as String).contains(subjectFragment)) continue;
        final message = await read(
          mail.replace(path: '/api/v1/message/${summary['ID']}'),
        );
        final code = RegExp(r'Vela code: ([0-9]{6})')
            .firstMatch('${message['Text']} ${message['HTML']}');
        if (code != null) return code.group(1)!;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    throw StateError('Expected local OTP email did not arrive');
  } finally {
    http.close(force: true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final channel in AccountOtpChannel.values) {
    test(
      'local Auth ${channel.name}: binds guest, switches and restores the original diary',
      () async {
        final root = Platform.environment['VELA_OTP_TEST_STACK'];
        if (root == null) {
          throw StateError('Set VELA_OTP_TEST_STACK to the disposable stack');
        }
        final result = await Process.run(
          'supabase',
          ['status', '-o', 'json'],
          workingDirectory: root,
          environment: {'DO_NOT_TRACK': '1'},
        );
        expect(
          result.exitCode,
          0,
          reason: 'Start the disposable Supabase stack first',
        );
        final cfg = jsonDecode(result.stdout as String) as Map<String, dynamic>;
        final url = cfg['API_URL'] as String;
        final mail = Uri.parse(
          cfg['MAILPIT_URL'] ?? cfg['INBUCKET_URL'] ?? 'http://127.0.0.1:55324',
        );
        expect(Uri.parse(url).port, 55321);
        expect(mail.port, 55324);
        for (final uri in [Uri.parse(url), mail]) {
          expect(uri.host, isIn(['localhost', '127.0.0.1', '::1']));
        }
        final origin = SupabaseClient(url, cfg['ANON_KEY']);
        final second = SupabaseClient(url, cfg['ANON_KEY']);
        final admin = SupabaseClient(url, cfg['SERVICE_ROLE_KEY']);
        final owners = <String>[];
        try {
          final firstDir = isolatedDirectory();
          final first = AccountService(
            await openPreferences(firstDir),
            firstDir,
            origin,
          );
          final owner = (await origin.auth.signInAnonymously()).user!.id;
          owners.add(owner);
          final id = newJournalId();
          await origin.from('journal_entries').insert({
            'id': id,
            'user_id': owner,
            'local_date_key': '2026-12-10',
            'content': 'Synthetic OTP restore check',
          });
          final email = channel == AccountOtpChannel.email;
          final contact = email
              ? 'otp-${DateTime.now().microsecondsSinceEpoch}@example.test'
              : '+8613800000001';
          await first.requestOtp(channel, contact, bind: true, owner: owner);
          final boundCode = email
              ? await emailCode(mail, contact, 'Vela test link')
              : '123456';
          await first.confirmOtp(
            channel,
            contact,
            boundCode,
            bind: true,
            owner: owner,
          );
          expect(origin.auth.currentUser!.id == owner, isTrue);
          expect(origin.auth.currentUser!.isAnonymous, isFalse);

          final cleanDir = isolatedDirectory();
          final clean = AccountService(
            await openPreferences(cleanDir),
            cleanDir,
            second,
          );
          final newGuest = (await second.auth.signInAnonymously()).user!.id;
          owners.add(newGuest);
          expect(newGuest != owner, isTrue);
          final freshJournal = JournalRepository(cleanDir, second);
          expect(freshJournal.loadAll(), isEmpty);
          await Future<void>.delayed(const Duration(seconds: 2));
          await clean.requestOtp(
            channel,
            contact,
            bind: false,
            owner: newGuest,
          );
          final loginCode = email
              ? await emailCode(mail, contact, 'Vela test sign in')
              : '123456';
          if (email) {
            final wrong = loginCode == '000000' ? '999999' : '000000';
            await expectLater(
              clean.confirmOtp(
                channel,
                contact,
                wrong,
                bind: false,
                owner: newGuest,
              ),
              throwsA(isA<AuthException>()),
            );
            expect(second.auth.currentUser!.id == newGuest, isTrue);
            expect(clean.needsHydration, isFalse);
          }
          await clean.confirmOtp(
            channel,
            contact,
            loginCode,
            bind: false,
            owner: newGuest,
          );
          expect(second.auth.currentUser!.id == owner, isTrue);
          expect(clean.needsHydration, isFalse);
          expect(freshJournal.loadAll().single.id == id, isTrue);
        } finally {
          for (final owner in owners) {
            await admin.auth.admin.deleteUser(owner);
          }
          await origin.dispose();
          await second.dispose();
          await admin.dispose();
        }
      },
    );
  }
}
