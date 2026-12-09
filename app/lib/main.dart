import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/services.dart';

import 'app.dart';
import 'features/billing/billing_service.dart';
import 'core/supabase/vela_supabase.dart';
import 'features/account/account_service.dart';
import 'features/journal/data/journal_repository.dart';
import 'features/onboarding/data/profile_repository.dart';
import 'features/tarot/data/tarot_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final directory = await getApplicationDocumentsDirectory();
  final pending = AccountService.hasPendingCleanup(prefs);
  final client = await initializeVelaSupabase(resumeDeletion: pending);
  if (!pending) {
    try {
      await BillingService.configure(client?.auth.currentUser?.id);
    } on PlatformException catch (e) {
      // The store can be retried from the paywall while journaling remains available.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: StateError('Store initialization failed: ${e.code}'),
        ),
      );
    }
  }
  if (pending) await AccountService(prefs, directory, client).deleteAccount();
  if (!pending &&
      client != null &&
      prefs.getString('legacyCacheOwner') == null &&
      !await prefs.setString('legacyCacheOwner', client.auth.currentUser!.id)) {
    throw StateError('Could not record the local cache owner');
  }
  if (!pending &&
      client != null &&
      prefs.getString('legacyCacheOwner') == client.auth.currentUser!.id &&
      prefs.getBool('legacyCloudSynced') != true) {
    // Only the first signed-in account inherits the previous local-only cache.
    await ProfileRepository(prefs, client).importLocalCache();
    await JournalRepository(directory, client).importLocalCache(directory);
    if (!await prefs.setBool('legacyCacheImported', true) ||
        !await prefs.setBool('legacyCloudSynced', true)) {
      throw StateError('Could not record local cache migration');
    }
  }
  if (!pending &&
      client != null &&
      prefs.getString('legacyCacheOwner') == client.auth.currentUser!.id &&
      prefs.getBool('localTarotImported') != true) {
    await TarotRepository(directory, client).importLocalCache();
    if (!await prefs.setBool('localTarotImported', true)) {
      throw StateError('Could not record local tarot migration');
    }
  }
  runApp(
    ProviderScope(
      overrides: [
        velaSupabaseProvider.overrideWithValue(client),
        sharedPreferencesProvider.overrideWithValue(prefs),
        journalDirectoryProvider.overrideWithValue(directory),
      ],
      child: const VelaApp(),
    ),
  );
}
