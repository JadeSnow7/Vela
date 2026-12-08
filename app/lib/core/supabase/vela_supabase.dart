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
    await client.auth.signInAnonymously();
  } else if (client.auth.currentSession!.isExpired) {
    await client.auth.refreshSession();
  }
  return client;
}
