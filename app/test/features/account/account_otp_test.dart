import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/features/account/account_otp.dart';

void main() {
  test('normalizes only valid email and phone contacts', () {
    expect(AccountOtpChannel.email.normalize(' A@QQ.com '), 'a@qq.com');
    expect(AccountOtpChannel.email.normalize('a @qq.com'), isNull);
    expect(
      AccountOtpChannel.phone.normalize('138 0000 0001'),
      '+8613800000001',
    );
    expect(
      AccountOtpChannel.phone.normalize('+86 138 0000 0001'),
      '+8613800000001',
    );
    expect(
      AccountOtpChannel.phone.normalize('+1 (415) 555-0135'),
      '+14155550135',
    );
    expect(AccountOtpChannel.phone.normalize('13800000001x'), isNull);
    expect(AccountOtpChannel.phone.normalize('23800000001'), isNull);
  });

  test('binding and account login use different Auth operations', () {
    expect(AccountOtpChannel.email.type(bind: true), OtpType.emailChange);
    expect(AccountOtpChannel.email.type(bind: false), OtpType.email);
    expect(AccountOtpChannel.phone.type(bind: true), OtpType.phoneChange);
    expect(AccountOtpChannel.phone.type(bind: false), OtpType.sms);
  });
}
