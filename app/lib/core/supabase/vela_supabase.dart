import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final velaSupabaseProvider = Provider<SupabaseClient?>((ref) => null);

Future<SupabaseClient?> initializeVelaSupabase({
  bool resumeDeletion = false,
}) async {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isEmpty && key.isEmpty) return null;
  if (url.isEmpty || key.isEmpty) {
    throw StateError('Supply both SUPABASE_URL and SUPABASE_ANON_KEY.');
  }
  final backend = await Supabase.initialize(url: url, publishableKey: key);
  final client = backend.client;
  if (resumeDeletion) return client;
  if (client.auth.currentSession == null) {
    await _retryAuth(client.auth.signInAnonymously);
  } else if (client.auth.currentSession!.isExpired) {
    final owner = client.auth.currentUser!.id;
    try {
      await _retryAuth(client.auth.refreshSession);
    } on AuthRetryableFetchException {
      // A returning user can still open their own cache while offline.
      if (client.auth.currentUser?.id != owner) rethrow;
    }
  }
  return client;
}

Future<void> _retryAuth(Future<AuthResponse> Function() request) async {
  for (var attempt = 1; ; attempt++) {
    try {
      await request();
      return;
    } on AuthRetryableFetchException {
      if (attempt == 3) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
    }
  }
}
