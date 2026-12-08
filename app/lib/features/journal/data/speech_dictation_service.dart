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
        _notify?.call(
          error.errorMsg.contains('permission')
              ? DictationState.denied
              : DictationState.unavailable,
        );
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
    final languages = await _speech.locales();
    if (session != _session) return;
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
    if (match == null) {
      onState(DictationState.unsupportedLanguage);
      return;
    }
    await _speech.listen(
      onResult: (result) {
        if (session == _session) onWords(result.recognizedWords);
      },
      listenOptions: SpeechListenOptions(
        localeId: match.localeId,
        listenMode: ListenMode.dictation,
        cancelOnError: true,
      ),
    );
    // The plugin can complete listen() without starting an audio session.
    if (session == _session && !_speech.isListening && _notify != null) {
      onState(DictationState.unavailable);
    }
  }

  Future<void> stop() => _speech.stop();

  Future<void> cancel() async {
    _session++;
    _notify = null;
    await _speech.cancel();
  }
}
