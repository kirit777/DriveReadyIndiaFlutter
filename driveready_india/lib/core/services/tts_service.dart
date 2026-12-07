import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    try {
      _tts.setCompletionHandler(() {
        isSpeaking.value = false;
      });
      _tts.setCancelHandler(() {
        isSpeaking.value = false;
      });
      _tts.setErrorHandler((dynamic _) {
        isSpeaking.value = false;
      });
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(1.0);
    } on MissingPluginException {
      isSpeaking.value = false;
    } catch (_) {
      isSpeaking.value = false;
    }
  }

  String _ttsLocaleFor(String languageCode) {
    return switch (languageCode) {
      'hi' => 'hi-IN',
      'gu' => 'gu-IN',
      _ => 'en-IN',
    };
  }

  Future<void> speak({
    required String text,
    required String languageCode,
  }) async {
    final String cleaned = text.trim();
    if (cleaned.isEmpty) {
      return;
    }
    await _ensureInitialized();
    try {
      await _tts.stop();
      await _tts.setLanguage(_ttsLocaleFor(languageCode));
      isSpeaking.value = true;
      await _tts.speak(cleaned);
    } on MissingPluginException {
      isSpeaking.value = false;
    } catch (_) {
      isSpeaking.value = false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } on MissingPluginException {
      // Ignore in headless/test environments without native TTS engine
    } catch (_) {
      // Ignore platform errors safely
    } finally {
      isSpeaking.value = false;
    }
  }

  void dispose() {
    isSpeaking.dispose();
  }
}

final Provider<TtsService> ttsServiceProvider = Provider<TtsService>((Ref ref) {
  final TtsService service = TtsService();
  ref.onDispose(() {
    service.stop();
    service.dispose();
  });
  return service;
});
