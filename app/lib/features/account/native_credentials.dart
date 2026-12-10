import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

bool hasGoogleClientIds({
  required bool isIos,
  required String iosClientId,
  required String webClientId,
}) => webClientId.isNotEmpty && (!isIos || iosClientId.isNotEmpty);

bool get isGoogleConfigured => hasGoogleClientIds(
  isIos: Platform.isIOS,
  iosClientId: googleIosClientId,
  webClientId: googleWebClientId,
);

Future<void>? _googleInitialization;
Future<void> initializeGoogle() async {
  if (!isGoogleConfigured) {
    throw StateError('Missing Google client IDs');
  }
  try {
    await (_googleInitialization ??= GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS ? googleIosClientId : null,
      serverClientId: googleWebClientId,
    ));
  } catch (_) {
    _googleInitialization = null;
    rethrow;
  }
}

typedef NativeCredentials = ({
  String idToken,
  String? accessToken,
  String? nonce,
  String? subject,
});

Future<NativeCredentials> credentialsFor(OAuthProvider provider) async {
  if (provider == OAuthProvider.apple) {
    final random = Random.secure();
    final nonce = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    );
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email],
      nonce: sha256.convert(utf8.encode(nonce)).toString(),
    );
    final token = credential.identityToken;
    if (token == null || token.isEmpty) {
      throw StateError('Missing Apple ID token');
    }
    return (
      idToken: token,
      nonce: nonce,
      accessToken: null,
      subject: credential.userIdentifier,
    );
  }
  await initializeGoogle();
  final account = await GoogleSignIn.instance.authenticate();
  final token = account.authentication.idToken;
  if (token == null || token.isEmpty) {
    throw StateError('Missing Google ID token');
  }
  // Android Credential Manager supplies the ID token directly. An additional
  // Google Play services authorization request requires at least one scope.
  final authorization = Platform.isAndroid
      ? null
      : await account.authorizationClient.authorizationForScopes([]);
  return (
    idToken: token,
    accessToken: authorization?.accessToken,
    nonce: null,
    subject: account.id,
  );
}

bool authorizationCancelled(Object error) =>
    error is SignInWithAppleAuthorizationException &&
        error.code == AuthorizationErrorCode.canceled ||
    error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.canceled;
