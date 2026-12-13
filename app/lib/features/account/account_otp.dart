import 'package:supabase_flutter/supabase_flutter.dart';

enum AccountOtpChannel {
  email,
  phone;

  bool get enabled => switch (this) {
    email => const bool.fromEnvironment('VELA_EMAIL_OTP'),
    phone => const bool.fromEnvironment('VELA_PHONE_OTP'),
  };

  String? normalize(String input) {
    final value = input.trim();
    if (this == email) {
      return value.length <= 254 &&
              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
          ? value.toLowerCase()
          : null;
    }
    final compact = value.replaceAll(RegExp(r'[ ()-]'), '');
    if (RegExp(r'^1[3-9][0-9]{9}$').hasMatch(compact)) return '+86$compact';
    return RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(compact) ? compact : null;
  }

  OtpType type({required bool bind}) => switch ((this, bind)) {
    (email, true) => OtpType.emailChange,
    (phone, true) => OtpType.phoneChange,
    (email, false) => OtpType.email,
    (phone, false) => OtpType.sms,
  };

  String? contact(User? user) => switch (this) {
    email => user?.email,
    phone => user?.phone,
  };

  bool verified(User user, String expected) => switch (this) {
    email => user.emailConfirmedAt != null && user.email == expected,
    phone =>
      user.phoneConfirmedAt != null &&
          user.phone?.replaceFirst(RegExp(r'^\+'), '') == expected.substring(1),
  };
}
