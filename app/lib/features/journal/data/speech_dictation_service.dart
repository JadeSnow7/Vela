import 'dart:io';
import 'dart:ui';

import 'package:speech_to_text/speech_to_text.dart';

enum DictationState {
  idle,
  starting,
  listening,
  finishing,
  denied,
  unavailable,
  unsupportedLanguage,
}

class SpeechDictationService {
  final _speech = SpeechToText();
  void Function(DictationState)? _notify;
  int _session = 0;

  Future<void> start(
    Locale locale,
    void Function(String) onWords,
    void Function(DictationState) onState,
  ) async {
    final session = ++_session;
    _notify = onState;
    onState(DictationState.starting);
    final available = await _speech.initialize(
      onStatus: (status) {
        switch (status) {
          case SpeechToText.listeningStatus:
            _notify?.call(DictationState.listening);
          case SpeechToText.notListeningStatus:
            _notify?.call(DictationState.finishing);
          case SpeechToText.doneStatus:
            _notify?.call(DictationState.idle);
        }
      },
      onError: (error) {
        _notify?.call(switch (error.errorMsg) {
          'error_language_not_supported' ||
          'error_language_unavailable' => DictationState.unsupportedLanguage,
          final message when message.contains('permission') =>
            DictationState.denied,
          _ => DictationState.unavailable,
        });
        _notify = null;
      },
    );
    if (session != _session) return;
    if (!available) {
      final permitted = await _speech.hasPermission;
      if (session == _session) {
        onState(permitted ? DictationState.unavailable : DictationState.denied);
      }
      return;
    }
    // On Android 13+ the plugin may never return locales without an on-device
    // recognizer. The recognition service accepts a language tag directly.
    final localeId = Platform.isAndroid
        ? locale.toLanguageTag()
        : await _supportedLocale(locale);
    if (session != _session) return;
    if (localeId == null) {
      onState(DictationState.unsupportedLanguage);
      return;
    }
    await _speech.listen(
      onResult: (result) {
        if (session == _session) onWords(result.recognizedWords);
      },
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenMode: ListenMode.dictation,
        cancelOnError: true,
      ),
    );
    // The plugin can complete listen() without starting an audio session.
    if (session == _session && !_speech.isListening && _notify != null) {
      onState(DictationState.unavailable);
    }
  }

  Future<String?> _supportedLocale(Locale locale) async {
    final languages = await _speech.locales();
    final tag = locale.toLanguageTag().toLowerCase();
    String normalized(String id) => id.replaceAll('_', '-').toLowerCase();
    final exact = languages
        .where((l) => normalized(l.localeId) == tag)
        .firstOrNull;
    final match =
        exact ??
        languages
            .where(
              (l) =>
                  normalized(l.localeId).split('-').first ==
                  locale.languageCode,
            )
            .firstOrNull;
    return match?.localeId;
  }

  Future<void> stop() => _speech.stop();

  Future<void> cancel() async {
    _session++;
    _notify = null;
    await _speech.cancel();
  }
}
