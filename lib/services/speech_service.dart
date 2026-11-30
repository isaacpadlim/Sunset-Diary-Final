
import 'package:speech_to_text/speech_to_text.dart' as stt;

abstract class SpeechService {
  bool get isListening;

  Future<bool> initialize({
    required void Function() onDone,
    required void Function() onError,
  });

  Future<bool> start({
    required void Function(String) onText,
  });

  Future<void> stop();
  Future<void> cancel();
}

class DeviceSpeechService implements SpeechService {
  final stt.SpeechToText _speech = stt.SpeechToText();

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<bool> initialize({
    required void Function() onDone,
    required void Function() onError,
  }) async {
    return _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          onDone();
        }
      },
      onError: (error) {
        onError();
      },
    );
  }

  @override
  Future<bool> start({
    required void Function(String) onText,
  }) async {
    final locales = await _speech.locales();

    final spanishLocales = locales
        .where((locale) => locale.localeId.toLowerCase().startsWith('es'))
        .toList();

    if (spanishLocales.isEmpty) {
      return false;
    }

    final spanishLocale = spanishLocales.firstWhere(
          (locale) =>
      locale.localeId.toLowerCase().startsWith('es_mx') ||
          locale.localeId.toLowerCase().startsWith('es-mx'),
      orElse: () => spanishLocales.first,
    );

    await _speech.listen(
      onResult: (result) {
        onText(result.recognizedWords);
      },
      listenOptions: stt.SpeechListenOptions(
        localeId: spanishLocale.localeId,
      ),
    );

    return true;
  }

  @override
  Future<void> stop() async {
    await _speech.stop();
  }

  @override
  Future<void> cancel() async {
    await _speech.cancel();
  }
}
