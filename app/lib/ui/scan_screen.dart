import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/lcc_match.dart';
import '../core/leaf_color.dart';
import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../scan/frame_convert.dart';
import '../scan/leaf_photo.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'review_screen.dart';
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

  /// Leaf being retaken from the review screen.
  int? _retake;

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
    final s = AppScope.of(context);
    final target = _retake ?? s.nextSlot;
    if (target == null) {
      _stopCapture(null);
      return;
    }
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
      // No leaf in the frame is not a leaf photo: stay on this leaf.
      if (leaf.reason == LeafReason.noLeafFound) {
        _stopCapture(_leafReason(leaf.reason), error: true);
      } else {
        _fail(img, target, switch (leaf.reason) {
          LeafReason.tooMuchGlare => LeafProblem.glare,
          LeafReason.tooDark => LeafProblem.dark,
          _ => LeafProblem.leafSmall,
        }, _leafReason(leaf.reason));
      }
      return;
    }
    final m = matchLcc(leaf.lab!, kL: 2); // camera mode: exposure not controlled
    if (!m.ok) {
      _fail(img, target, m.reason == MatchReason.ambiguous ? LeafProblem.ambiguous : LeafProblem.far,
          _matchReason(m.reason));
      return;
    }
    _frameValues.add(m.lcc);
    if (_frameValues.length >= _framesPerLeaf) {
      final v = medianOfFrames(_frameValues);
      s.setShot(target, LeafShot.ok(v, photo: _photo(img)));
      HapticFeedback.mediumImpact();
      final t = AppLocalizations.of(context);
      _stopCapture(t.leafRecorded(digits(context, '${target + 1}'), num1(context, v)));
      _afterShot(ok: true);
    }
  }

  /// Marks the leaf for a retake and moves on (or stays, when retaking).
  void _fail(CameraImage img, int target, LeafProblem p, String longReason) {
    final t = AppLocalizations.of(context);
    AppScope.of(context).setShot(target, LeafShot.failed(p, photo: _photo(img)));
    _stopCapture(
        _retake != null
            ? longReason
            : t.leafFailedNext(digits(context, '${target + 1}'), problemText(t, p)),
        error: true);
    _afterShot(ok: false);
  }

  void _afterShot({required bool ok}) {
    final s = AppScope.of(context);
    if (_retake != null) {
      if (ok) {
        _retake = null;
        _openReview();
      }
    } else if (s.allTaken) {
      _openReview();
    }
  }

  Uint8List? _photo(CameraImage img) {
    try {
      final rgb = cameraImageToRgb(img, step: 2);
      return rgb == null ? null : leafPhotoBmp(rgb, sensorOrientation: _cam!.description.sensorOrientation);
    } on Object {
      return null; // the reading still counts without a photo
    }
  }

  /// Review screen; it returns a leaf index when the farmer wants to retake one.
  Future<void> _openReview() async {
    final i = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
    if (!mounted) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _retake = i;
      _message = i == null ? null : t.retakingLeaf(digits(context, '${i + 1}'));
      _messageIsError = false;
    });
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

  void _stopCapture(String? msg, {bool error = false}) {
    if (!mounted) return;
    if (error) HapticFeedback.heavyImpact();
    setState(() {
      _capturing = false;
      _frameValues.clear();
      _message = msg;
      _messageIsError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final count = s.takenCount;
    final reviewNow = _retake == null && s.allTaken;
    return AppPage(
      title: _retake != null
          ? t.retakingLeaf(digits(context, '${_retake! + 1}'))
          : t.leafCounter(digits(context, '$count'), digits(context, '$readingsPerField')),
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
            for (final x in s.shots)
              if (x != null)
                Chip(
                  label: Text(x.ok ? num1(context, x.lcc!) : '!'),
                  backgroundColor: x.ok ? AppColors.card : AppColors.danger,
                ),
          ]),
        ),
      ]),
      bottom: Row(children: [
        if (count > 0 && _retake == null)
          IconButton(
            tooltip: t.undo,
            iconSize: 32,
            onPressed: _capturing ? null : s.removeLastShot,
            icon: const Icon(Icons.undo),
          ),
        Expanded(
          child: reviewNow
              ? FilledButton.icon(
                  icon: const Icon(Icons.grid_view, size: 28),
                  label: Text(t.checkLeaves),
                  onPressed: _openReview,
                )
              : FilledButton.icon(
            icon: const Icon(Icons.camera, size: 28),
            // Same leaf again after a retake failure or with no leaf in the frame.
            label: Text(_messageIsError && (_retake != null || _message == t.reasonNoLeaf)
                ? t.rescan
                : t.capture),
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
