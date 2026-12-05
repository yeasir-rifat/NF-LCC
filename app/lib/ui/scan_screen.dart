import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/lcc_match.dart';
import '../core/leaf_color.dart';
import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../scan/frame_convert.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'result_screen.dart';
import 'theme.dart';
import 'widgets.dart';

const _framesPerLeaf = 5;

class ScanScreen extends StatefulWidget {
  /// Shown instead of the live camera (screenshots/tests only).
  @visibleForTesting
  final Widget? previewOverride;

  /// Status message to show with [previewOverride] (screenshots/tests only).
  @visibleForTesting
  final String? messageOverride;

  const ScanScreen({super.key, this.previewOverride, this.messageOverride});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _cam;
  String? _error;
  bool _capturing = false;
  final List<double> _frameValues = [];
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _message = widget.messageOverride;
    if (widget.previewOverride == null) _init();
  }

  Future<void> _init() async {
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cams.first);
      final cam = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: isIos ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
      );
      await cam.initialize();
      await cam.setFlashMode(FlashMode.off); // README §4: no flash
      await cam.startImageStream(_onFrame);
      if (!mounted) return;
      setState(() => _cam = cam);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = e.code);
    } on Exception catch (e) {
      // e.g. no camera on the device, or the plugin is unavailable
      if (mounted) setState(() => _error = e.runtimeType.toString());
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  void _onFrame(CameraImage img) {
    if (!_capturing) return;
    final rgb = cameraImageToRgb(img);
    if (rgb == null) return;
    // Sensor frames are landscape; the on-screen horizontal guide frame is a
    // vertical band in sensor coordinates on most phones (sensorOrientation 90/270).
    final rotated = (_cam!.description.sensorOrientation % 180) != 0;
    final roi = rotated
        ? Roi.center(rgb.width, rgb.height, fw: 0.3, fh: 0.6)
        : Roi.center(rgb.width, rgb.height, fw: 0.6, fh: 0.3);
    final leaf = extractLeafColor(rgb, roi: roi);
    if (!leaf.ok) {
      _stopCapture(_leafReason(leaf.reason), error: true);
      return;
    }
    final m = matchLcc(leaf.lab!, kL: 2); // camera mode: exposure not controlled
    if (!m.ok) {
      _stopCapture(_matchReason(m.reason), error: true);
      return;
    }
    _frameValues.add(m.lcc);
    if (_frameValues.length >= _framesPerLeaf) {
      final v = medianOfFrames(_frameValues);
      final s = AppScope.of(context);
      s.addReading(v);
      HapticFeedback.mediumImpact();
      final t = AppLocalizations.of(context);
      _stopCapture(t.leafRecorded(digits(context, '${s.currentReadings.length}'), num1(context, v)));
      if (s.currentReadings.length >= readingsPerField) _finish();
    }
  }

  String _leafReason(LeafReason r) {
    final t = AppLocalizations.of(context);
    return switch (r) {
      LeafReason.noLeafFound => t.reasonNoLeaf,
      LeafReason.leafTooSmall => t.reasonLeafSmall,
      LeafReason.tooMuchGlare => t.reasonGlare,
      LeafReason.tooDark => t.reasonDark,
      LeafReason.ok => '',
    };
  }

  String _matchReason(MatchReason r) {
    final t = AppLocalizations.of(context);
    return r == MatchReason.ambiguous ? t.reasonAmbiguous : t.reasonFar;
  }

  void _stopCapture(String msg, {bool error = false}) {
    if (!mounted) return;
    if (error) HapticFeedback.heavyImpact();
    setState(() {
      _capturing = false;
      _frameValues.clear();
      _message = msg;
      _messageIsError = error;
    });
  }

  void _finish() {
    final advice = AppScope.of(context).finishSession(DateTime.now());
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => ResultScreen(advice: advice)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final count = s.currentReadings.length;
    return AppPage(
      title: t.leafCounter(digits(context, '$count'), digits(context, '$readingsPerField')),
      body: Column(children: [
        Expanded(
          child: _error != null
              ? Center(child: Text('${t.cameraDenied} ($_error)'))
              : _cam == null && widget.previewOverride == null
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(fit: StackFit.expand, children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: widget.previewOverride ?? CameraPreview(_cam!),
                      ),
                      Center(
                        child: FractionallySizedBox(
                          widthFactor: 0.6,
                          heightFactor: 0.3,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: _capturing ? AppColors.gold : AppColors.lime, width: 4),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _message ?? t.scanHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: _messageIsError ? AppColors.danger : AppColors.text,
                            ),
                          ),
                        ),
                      ),
                    ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Wrap(spacing: 6, children: [
            for (final r in s.currentReadings)
              Chip(label: Text(num1(context, r)), backgroundColor: AppColors.card),
          ]),
        ),
      ]),
      bottom: Row(children: [
        if (count > 0)
          IconButton(
            tooltip: t.undo,
            iconSize: 32,
            onPressed: _capturing ? null : s.removeLastReading,
            icon: const Icon(Icons.undo),
          ),
        Expanded(
          child: FilledButton.icon(
            icon: const Icon(Icons.camera, size: 28),
            label: Text(_message != null && _messageIsError ? t.rescan : t.capture),
            onPressed: (_cam == null && widget.previewOverride == null) || _capturing
                ? null
                : () => setState(() {
                      _frameValues.clear();
                      _message = null;
                      _capturing = true;
                    }),
          ),
        ),
      ]),
    );
  }
}
