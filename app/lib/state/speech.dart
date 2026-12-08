import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeakResult { started, stopped, noVoice, unavailable }

/// Reads instructions aloud with the phone's own text-to-speech engine
/// (works offline once the voice is installed on the phone).
class Speech {
  Speech._();
  static final instance = Speech._();

  /// True while something is being read aloud.
  final speaking = ValueNotifier<bool>(false);

  FlutterTts? _tts;
  final Map<bool, String?> _voice = {};

  static const _bn = ['bn-BD', 'bn-IN', 'bn'];
  static const _en = ['en-IN', 'en-US', 'en-GB', 'en'];

  FlutterTts _engine() {
    final old = _tts;
    if (old != null) return old;
    final t = _tts = FlutterTts();
    void done() => speaking.value = false;
    t.setCompletionHandler(done);
    t.setCancelHandler(done);
    t.setErrorHandler((_) => done());
    return t;
  }

  Future<String?> _pickLanguage(FlutterTts t, bool bangla) async {
    if (_voice.containsKey(bangla)) return _voice[bangla];
    String? found;
    for (final l in bangla ? _bn : _en) {
      if (await t.isLanguageAvailable(l) == true) {
        found = l;
        break;
      }
    }
    return _voice[bangla] = found;
  }

  /// Reads [text] aloud, or stops if already reading.
  Future<SpeakResult> toggle(String text, {required bool bangla}) async {
    try {
      final t = _engine();
      if (speaking.value) {
        await stop();
        return SpeakResult.stopped;
      }
      final lang = await _pickLanguage(t, bangla);
      if (lang == null) return SpeakResult.noVoice;
      await t.setLanguage(lang);
      await t.setSpeechRate(0.45); // slow and clear
      speaking.value = true;
      await t.speak(text);
      return SpeakResult.started;
    } on MissingPluginException {
      speaking.value = false;
      return SpeakResult.unavailable;
    } on PlatformException {
      speaking.value = false;
      return SpeakResult.unavailable;
    }
  }

  /// Reads [text] aloud, cutting off anything still being read
  /// (live guidance on the camera screen).
  Future<SpeakResult> say(String text, {required bool bangla}) async {
    try {
      final t = _engine();
      final lang = await _pickLanguage(t, bangla);
      if (lang == null) return SpeakResult.noVoice;
      if (speaking.value) await t.stop();
      await t.setLanguage(lang);
      await t.setSpeechRate(0.5);
      speaking.value = true;
      await t.speak(text);
      return SpeakResult.started;
    } on MissingPluginException {
      speaking.value = false;
      return SpeakResult.unavailable;
    } on PlatformException {
      speaking.value = false;
      return SpeakResult.unavailable;
    }
  }

  Future<void> stop() async {
    speaking.value = false;
    try {
      await _tts?.stop();
    } on MissingPluginException {
      // No engine (tests).
    }
  }
}
