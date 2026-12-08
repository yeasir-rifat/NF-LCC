import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/speech.dart';
import 'design.dart';
import 'format.dart';

/// Speaker button for the top-right corner: reads [text] aloud.
/// Plain icon, no background. Shows a stop icon while reading.
class DlSpeaker extends StatefulWidget {
  final String text;
  const DlSpeaker({super.key, required this.text});

  @override
  State<DlSpeaker> createState() => _DlSpeakerState();
}

class _DlSpeakerState extends State<DlSpeaker> {
  bool _mine = false;

  @override
  void dispose() {
    if (_mine) Speech.instance.stop();
    super.dispose();
  }

  Future<void> _tap() async {
    final t = AppLocalizations.of(context);
    final bangla = isBn(context);
    final r = await Speech.instance.toggle(widget.text, bangla: bangla);
    _mine = r == SpeakResult.started;
    if (!mounted) return;
    if (r == SpeakResult.noVoice || r == SpeakResult.unavailable) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(bangla ? t.noBanglaVoice : t.noVoice)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: Speech.instance.speaking,
      builder: (context, on, _) => IconButton(
        tooltip: on ? t.stopListening : t.listen,
        onPressed: _tap,
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
        icon: Icon(on ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
            color: Dl.primary, size: 26),
      ),
    );
  }
}
