import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/capture_coach.dart';
import '../core/frame_quality.dart';
import '../l10n/app_localizations.dart';
import '../scan/frame_analyzer.dart';
import '../scan/frame_convert.dart';
import '../scan/guide_mapping.dart';
import '../state/app_state.dart';
import '../state/speech.dart';
import 'design.dart';
import 'format.dart';
import 'review_screen.dart';

const _bg = Color(0xFF0B1510);
const _slotLine = Color(0xFF3E5446);
const _shadow = [
  Shadow(color: Color(0xD9000000), blurRadius: 2, offset: Offset(0, 1)),
  Shadow(color: Color(0x8C000000), blurRadius: 10),
];

/// Camera screen (design: Camera.dc.html, CameraWarn.dc.html).
///
/// Every frame is checked on a background isolate (leaf in the box, light,
/// sharpness, movement, colour). When all is right and the phone is still,
/// the leaf is taken on its own; the farmer can also press the button.
class ScanScreen extends StatefulWidget {
  /// Shown instead of the live camera (screenshots/tests only).
  @visibleForTesting
  final Widget? previewOverride;

  /// Check to show instead of the live one (screenshots/tests only).
  @visibleForTesting
  final Check? checkOverride;

  /// Progress line to show (screenshots/tests only).
  @visibleForTesting
  final double? progressOverride;

  const ScanScreen({super.key, this.previewOverride, this.checkOverride, this.progressOverride});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

/// What the bottom panel says.
typedef _Status = ({String title, String body, String? tag, bool warn, String hint});

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _cam;
  String? _error;
  FrameAnalyzer? _analyzer;
  final _coach = CaptureCoach(framesPerLeaf: 5);

  /// Leaf being retaken from the review screen.
  int? _retake;

  // Guide frame on screen, from the last layout (for the frame checks).
  Size _view = Size.zero;
  Rect _frame = Rect.zero, _inner = Rect.zero;

  DateTime _lastSent = DateTime(0);
  bool _handling = false;
  bool _flash = false;
  bool _exposureLocked = false;

  /// Short message after a leaf, shown instead of the live check.
  _Status? _note;
  Timer? _noteTimer;

  // Camera opening: one at a time; a newer request makes an older one stale.
  bool _opening = false;
  int _openGen = 0;
  Timer? _watchdog;
  DateTime? _streamSince;
  int _restarts = 0;

  // Health of the frame checks, for the watchdog and the diagnostics line
  // (long-press the leaf count).
  int _framesIn = 0, _checked = 0, _errors = 0;
  DateTime? _lastResult;
  String? _lastError;
  FrameQuality? _lastQ;
  String _frameInfo = '';
  bool _diag = false;

  bool _voice = false;
  String? _spoken;
  DateTime _lastSpoke = DateTime(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    if (widget.previewOverride == null) {
      _init();
      FrameAnalyzer.start().then((a) {
        if (mounted) {
          _analyzer = a;
        } else {
          a.dispose();
        }
      });
      _watchdog = Timer.periodic(const Duration(seconds: 1), (_) => _checkHealth());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setPreferredOrientations(const []);
    _noteTimer?.cancel();
    _watchdog?.cancel();
    _openGen++;
    _cam?.dispose();
    _analyzer?.dispose();
    if (_voice) Speech.instance.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.previewOverride != null) return;
    // Free the camera when the app goes to the background and open it
    // again on return. Not on "inactive": the camera permission dialog
    // makes the app inactive while the camera is still being opened, and
    // closing then would leave the preview without frames.
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _openGen++; // an opening in progress is now stale
      final cam = _cam;
      if (cam != null) {
        setState(() => _cam = null);
        cam.dispose();
      }
    } else if (state == AppLifecycleState.resumed && _cam == null && !_opening) {
      _init();
    }
  }

  Future<void> _init() async {
    if (_opening) return;
    _opening = true;
    final gen = ++_openGen;
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    if (mounted) setState(() => _error = null);
    CameraController? opened;
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      final cam = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: isIos ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
      );
      opened = cam;
      await cam.initialize();
      Future<void> tryDo(Future<void> Function() f) async {
        try {
          await f();
        } on Object {
          // Not every phone supports every control; the checks still work.
        }
      }

      await tryDo(() => cam.setFlashMode(FlashMode.off)); // README §4: no flash
      await tryDo(() => cam.lockCaptureOrientation(DeviceOrientation.portraitUp));
      await tryDo(() => cam.setFocusMode(FocusMode.auto));
      await tryDo(() => cam.setExposureMode(ExposureMode.auto));
      // Focus and meter the light on the leaf in the middle, not the sky.
      await tryDo(() => cam.setFocusPoint(const Offset(0.5, 0.5)));
      await tryDo(() => cam.setExposurePoint(const Offset(0.5, 0.5)));
      if (!mounted || gen != _openGen) {
        await cam.dispose();
        return;
      }
      _framesIn = 0;
      _streamSince = DateTime.now();
      await cam.startImageStream(_onFrame);
      if (!mounted || gen != _openGen) {
        await cam.dispose();
        return;
      }
      opened = null;
      setState(() => _cam = cam);
    } on CameraException catch (e) {
      if (mounted && gen == _openGen) setState(() => _error = e.code);
    } on Exception catch (e) {
      // e.g. no camera on the device, or the plugin is unavailable
      if (mounted && gen == _openGen) setState(() => _error = e.runtimeType.toString());
    } finally {
      if (opened != null) await opened.dispose().catchError((Object _) {});
      _opening = false;
      // Went to the background and came back while opening: open again.
      if (mounted &&
          gen != _openGen &&
          _cam == null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _init();
      }
    }
  }

  /// Once a second: restarts the camera if it sends no frames, and the
  /// checks if they stop answering, so the screen never just sits there.
  void _checkHealth() {
    if (!mounted) return;
    final now = DateTime.now();
    final cam = _cam, since = _streamSince;
    if (cam != null && _framesIn == 0 && since != null && now.difference(since) > const Duration(seconds: 3)) {
      if (_restarts < 3) {
        _restarts++;
        _restartCamera();
      } else {
        setState(() => _lastError = 'no frames from the camera');
      }
      return;
    }
    final last = _lastResult ?? since;
    if (_analyzer != null && _framesIn > 0 && last != null && now.difference(last) > const Duration(seconds: 4)) {
      // The background checks stopped: carry on in the app itself.
      final old = _analyzer;
      _analyzer = FrameAnalyzer.inline();
      _lastResult = now;
      _lastError = 'checks restarted';
      old?.dispose();
      if (_coach.phase == CoachPhase.capturing) setState(() => _coach.reset());
    }
  }

  Future<void> _restartCamera() async {
    final cam = _cam;
    _openGen++;
    setState(() => _cam = null);
    await cam?.dispose();
    if (mounted) _init();
  }

  /// Keeps the light the same across the burst of one leaf.
  Future<void> _lockExposure(bool lock) async {
    final cam = _cam;
    if (cam == null || lock == _exposureLocked) return;
    _exposureLocked = lock;
    try {
      await cam.setExposureMode(lock ? ExposureMode.locked : ExposureMode.auto);
    } on Object {
      // Not supported: fine.
    }
  }

  void _onFrame(CameraImage img) {
    _framesIn++;
    final a = _analyzer, cam = _cam;
    if (a == null || cam == null || _handling || _frame.isEmpty || !mounted) return;
    final now = DateTime.now();
    if (now.difference(_lastSent) < const Duration(milliseconds: 110)) return; // ~9 checks a second
    final f = frameData(img);
    if (f == null) {
      _frameInfo = 'format ${img.format.group.name} (${img.format.raw}) not used';
      return;
    }
    _frameInfo = '${f.width}x${f.height} ${f.format.name} ${f.planes.length}p';
    _lastSent = now;
    final o = cam.description.sensorOrientation;
    final job = AnalysisJob(
      f,
      guideToFrame(_frame, _view, f.width, f.height, o),
      guideToFrame(_inner, _view, f.width, f.height, o),
      o,
    );
    a.analyze(job).then((q) {
      if (q == null || !mounted) return;
      _checked++;
      _lastResult = DateTime.now();
      _lastQ = q;
      _onQuality(q);
    }, onError: (Object e) {
      _errors++;
      _lastError = '$e';
      if (_diag && mounted) setState(() {});
    });
  }

  int? _target(AppState s) => _retake ?? s.nextSlot;

  void _onQuality(FrameQuality q) {
    final s = AppScope.of(context);
    final target = _target(s);
    if (target == null || _handling) return;
    final wasCapturing = _coach.phase == CoachPhase.capturing;
    final e = _coach.onFrame(q, DateTime.now());
    final capturing = _coach.phase == CoachPhase.capturing;
    if (capturing != wasCapturing) _lockExposure(capturing);
    if (e != null) _handle(e, target);
    _speakStatus();
    setState(() {});
  }

  Future<void> _handle(CoachEvent e, int target) async {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final n = digits(context, '${target + 1}');
    _handling = true;
    try {
      switch (e) {
        case LeafDone(:final lcc):
          final photo = await _analyzer?.photo();
          if (!mounted) return;
          s.setShot(target, LeafShot.ok(lcc, photo: photo));
          HapticFeedback.mediumImpact();
          _blink();
          final v = num1(context, lcc);
          _showNote((title: t.camGotTitle(n), body: t.camGotBody(v), tag: null, warn: false, hint: t.camAutoHint));
          _say('${t.camGotTitle(n)}। LCC $v', force: true);
          _afterShot(ok: true);
        case LeafFailed(:final why):
          final photo = await _analyzer?.photo();
          if (!mounted) return;
          final p = _problem(why);
          s.setShot(target, LeafShot.failed(p, photo: photo));
          HapticFeedback.heavyImpact();
          _showNote((
            title: t.camFailTitle(n),
            body: t.camFailBody(problemText(t, p)),
            tag: null,
            warn: true,
            hint: t.camAutoHint,
          ));
          _say(t.camFailTitle(n), force: true);
          _afterShot(ok: false);
        case NoLeafToTake():
          HapticFeedback.heavyImpact();
          _showNote((title: t.camNoLeafTitle, body: t.camNoLeafBody, tag: null, warn: true, hint: t.camAutoHint));
      }
    } finally {
      _handling = false;
      if (mounted) setState(() {});
    }
  }

  static LeafProblem _problem(Check c) => switch (c) {
        Check.leafSmall => LeafProblem.leafSmall,
        Check.glare => LeafProblem.glare,
        Check.dark => LeafProblem.dark,
        Check.blurry || Check.moving => LeafProblem.blurry,
        Check.ambiguous => LeafProblem.ambiguous,
        _ => LeafProblem.far,
      };

  void _afterShot({required bool ok}) {
    final s = AppScope.of(context);
    if (_retake != null) {
      if (ok) {
        _retake = null;
        _openReview();
      } else {
        _coach.reset(); // still on the same leaf: try it again
      }
    } else if (s.allTaken) {
      _openReview();
    }
  }

  /// Review screen; it returns a leaf index when the farmer wants to retake one.
  Future<void> _openReview() async {
    final i = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
    if (!mounted) return;
    setState(() {
      _retake = i;
      _note = null;
      _coach.reset();
      _analyzer?.reset();
    });
  }

  void _blink() {
    setState(() => _flash = true);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _flash = false);
    });
  }

  void _showNote(_Status n) {
    _noteTimer?.cancel();
    setState(() => _note = n);
    _noteTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _note = null);
    });
  }

  // ---- voice guidance ----

  void _say(String text, {bool force = false}) {
    if (!_voice) return;
    final now = DateTime.now();
    if (!force && (text == _spoken || now.difference(_lastSpoke) < const Duration(milliseconds: 2500))) return;
    _spoken = text;
    _lastSpoke = now;
    Speech.instance.say(text, bangla: isBn(context));
  }

  void _speakStatus() {
    if (!_voice || _note != null) return;
    final st = _status(AppLocalizations.of(context), AppScope.of(context));
    if (st.warn || _coach.shown == Check.ok) _say(st.title);
  }

  Future<void> _toggleVoice() async {
    final t = AppLocalizations.of(context);
    if (_voice) {
      setState(() => _voice = false);
      await Speech.instance.stop();
      return;
    }
    final st = _status(t, AppScope.of(context));
    final r = await Speech.instance.say('${st.title}। ${st.body}', bangla: isBn(context));
    if (!mounted) return;
    if (r == SpeakResult.noVoice || r == SpeakResult.unavailable) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(isBn(context) ? t.noBanglaVoice : t.noVoice)));
      return;
    }
    setState(() {
      _voice = true;
      _spoken = st.title;
      _lastSpoke = DateTime.now();
    });
  }

  // ---- what the panel says ----

  _Status _status(AppLocalizations t, AppState s) {
    final note = _note;
    if (note != null && widget.checkOverride == null) return note;
    if (_coach.phase == CoachPhase.capturing) {
      return (title: t.camMeasuring, body: t.camHoldStill, tag: null, warn: false, hint: t.camAutoHint);
    }
    if (_target(s) == null) {
      return (title: t.checkLeaves, body: '', tag: null, warn: false, hint: '');
    }
    if (_coach.waitingForNextLeaf && widget.checkOverride == null) {
      return (title: t.camNextTitle, body: t.camNextBody, tag: null, warn: false, hint: t.camAutoHint);
    }
    final c = widget.checkOverride ?? _coach.shown ?? Check.noLeaf;
    return switch (c) {
      Check.ok => (title: t.camOkTitle, body: t.camOkBody, tag: null, warn: false, hint: t.camAutoHint),
      Check.noLeaf => (title: t.camNoLeafTitle, body: t.camNoLeafBody, tag: null, warn: false, hint: t.camAutoHint),
      Check.leafSmall => (title: t.camSmallTitle, body: t.camSmallBody, tag: t.tagFar, warn: true, hint: t.camFixHint),
      Check.glare => (
          title: t.camGlareTitle,
          body: t.camGlareBody,
          tag: t.tagGlare,
          warn: true,
          hint: t.camFixLightHint
        ),
      Check.dark => (title: t.camDarkTitle, body: t.camDarkBody, tag: t.tagDark, warn: true, hint: t.camFixLightHint),
      Check.blurry => (title: t.camBlurTitle, body: t.camBlurBody, tag: t.tagBlur, warn: true, hint: t.camFixHint),
      Check.moving => (
          title: t.camMovingTitle,
          body: t.camMovingBody,
          tag: t.tagMoving,
          warn: true,
          hint: t.camFixHint
        ),
      Check.colourFar => (
          title: t.camColourTitle,
          body: t.camColourBody,
          tag: t.tagColour,
          warn: true,
          hint: t.camFixHint
        ),
      Check.ambiguous => (title: t.camUnsureTitle, body: t.camUnsureBody, tag: null, warn: false, hint: t.camAutoHint),
    };
  }

  // ---- buttons ----

  Future<void> _close() async {
    final s = AppScope.of(context);
    if (s.takenCount == 0) {
      Navigator.pop(context);
      return;
    }
    final t = AppLocalizations.of(context);
    final stop = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: dlccLightTheme(),
        child: AlertDialog(
          title: Text(t.camStopTitle),
          content: Text(t.camStopBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.camContinue)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.camStop)),
          ],
        ),
      ),
    );
    if (stop == true && mounted) {
      s.startSession();
      Navigator.pop(context);
    }
  }

  void _showGuide() {
    final t = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Dl.surface,
      showDragHandle: true,
      isScrollControlled: true, // tall enough for large system text
      builder: (ctx) => Theme(
        data: dlccLightTheme(),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t.prepTitle, style: dlTs(21, 30, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final (icon, text) in [
                  (Icons.eco_outlined, t.prepLeaf),
                  (Icons.wb_shade_outlined, t.prepShade),
                  (Icons.health_and_safety_outlined, t.prepHealthy),
                  (Icons.grid_view, t.prepTen),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(icon, color: Dl.primary, size: 24),
                      const SizedBox(width: 12),
                      Expanded(child: Text(text, style: dlTs(16, 24))),
                    ]),
                  ),
                const SizedBox(height: 10),
                DlPrimaryButton(label: t.okGotIt, onTap: () => Navigator.pop(ctx)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _manual() {
    final s = AppScope.of(context);
    if (_target(s) == null) {
      _openReview();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _note = null;
      _coach.startManual();
    });
    _lockExposure(true);
  }

  // ---- layout ----

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final st = _status(t, s);
    final accent = st.warn ? Dl.warnOnDark : Dl.lime;
    final capturing = _coach.phase == CoachPhase.capturing;
    final progress = widget.progressOverride ?? _coach.progress;
    final ready = widget.previewOverride != null || _cam != null;

    return PopScope(
      canPop: s.takenCount == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: _bg,
          body: LayoutBuilder(builder: (context, c) {
            final pad = MediaQuery.paddingOf(context);
            final w = c.maxWidth, h = c.maxHeight;
            // Guide frame: tall and narrow like a rice leaf (design 120 x 350 on 390).
            final fw = (w * 0.31).clamp(100.0, 150.0);
            final top = pad.top + 128;
            final panel = 246 + pad.bottom;
            final room = (h - panel - 14 - 48 - 14 - top).clamp(150.0, double.infinity);
            final fh = (fw * 2.9).clamp(150.0, room);
            final frame = Rect.fromLTWH((w - fw) / 2, top, fw, fh);
            // Dashed leaf-centre box: the colour is read here.
            final inner = Rect.fromCenter(center: frame.center, width: fw * 0.30, height: fh * 0.343);
            _view = Size(w, h);
            _frame = frame;
            _inner = inner;

            return Stack(children: [
              Positioned.fill(child: _preview(t)),
              // Outside the frame: blurred and dimmed, so the eye goes to the leaf.
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipPath(
                    clipper: _Outside(frame),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: const ColoredBox(color: Color(0x8C0B1510)),
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 200,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x8C0B1510), Color(0x000B1510)],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(left: 4, right: 4, top: pad.top + 4, child: _topBar(t, s)),
              if (_diag) Positioned(left: 12, right: 12, top: pad.top + 52, child: _diagnostics()),
              Positioned(
                left: 32,
                right: 32,
                top: pad.top + 64,
                child: Text(t.camAim,
                    textAlign: TextAlign.center,
                    style: dlTs(20, 28, weight: FontWeight.w700, color: Colors.white).copyWith(shadows: _shadow)),
              ),
              Positioned.fromRect(
                rect: frame,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GuidePainter(color: accent, progress: progress, inner: inner.shift(-frame.topLeft)),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: frame,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _flash ? 0.85 : 0,
                    duration: const Duration(milliseconds: 120),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
              if (st.tag != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: frame.top - 14,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: Dl.error, borderRadius: BorderRadius.circular(999)),
                      child: Text(st.tag!, style: dlTs(13, 18, weight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: frame.bottom + 14,
                child: Center(child: _shutter(t, enabled: ready && !capturing, measuring: capturing)),
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: _panel(t, s, st, pad)),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _preview(AppLocalizations t) {
    final o = widget.previewOverride;
    if (o != null) return o;
    final cam = _cam;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${t.cameraDenied} ($_error)',
                textAlign: TextAlign.center, style: dlTs(17, 26, weight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _init,
              style: FilledButton.styleFrom(backgroundColor: Dl.lime, foregroundColor: Dl.ink),
              child: Text(t.camRetry),
            ),
          ]),
        ),
      );
    }
    if (cam == null || !cam.value.isInitialized) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(color: Dl.lime),
          const SizedBox(height: 12),
          Text(t.camStarting, style: dlTs(15, 22, color: Colors.white)),
        ]),
      );
    }
    // Fill the screen (cover); the guide mapping accounts for the crop.
    final ps = cam.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: ps.height, height: ps.width, child: CameraPreview(cam)),
      ),
    );
  }

  /// One line about the camera and the checks, for field testing.
  Widget _diagnostics() {
    final q = _lastQ;
    final parts = [
      _frameInfo.isEmpty ? 'no frame yet' : _frameInfo,
      'in $_framesIn · checked $_checked · errors $_errors',
      if (q != null)
        '${q.check.name} lcc ${q.lcc?.toStringAsFixed(1) ?? '-'} sharp ${q.sharpness.toStringAsFixed(0)} '
            'move ${q.motion.toStringAsFixed(3)} leaf ${(q.leafFraction * 100).round()}%',
      if (_lastError != null) 'last error: $_lastError',
    ];
    return DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xCC000000), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(parts.join('\n'),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.35, color: Colors.white)),
      ),
    );
  }

  Widget _topBar(AppLocalizations t, AppState s) {
    Widget icon(IconData i, String tip, VoidCallback onTap, {Color color = Colors.white}) => IconButton(
          tooltip: tip,
          onPressed: onTap,
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: Icon(i, size: 26, color: color, shadows: _shadow),
        );
    final white = dlTs(16, 30, weight: FontWeight.w700, color: Colors.white).copyWith(shadows: _shadow);
    final count = Text.rich(
      _retake != null
          ? TextSpan(text: t.retakingLeaf(digits(context, '${_retake! + 1}')), style: white.copyWith(fontSize: 18))
          : TextSpan(children: [
              TextSpan(text: digits(context, '${s.takenCount}'), style: white.copyWith(fontSize: 24)),
              TextSpan(text: ' ${t.camLeaves}', style: white),
            ]),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Row(children: [
      icon(Icons.close, t.camStop, _close),
      // Long-press: diagnostics line for field testing.
      Expanded(child: GestureDetector(onLongPress: () => setState(() => _diag = !_diag), child: count)),
      icon(Icons.help_outline, t.camGuide, _showGuide),
      icon(_voice ? Icons.volume_up : Icons.volume_up_outlined, _voice ? t.camVoiceOn : t.camVoiceOff, _toggleVoice,
          color: _voice ? Dl.lime : Colors.white),
    ]);
  }

  Widget _shutter(AppLocalizations t, {required bool enabled, required bool measuring}) => DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(999)),
          boxShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 16, offset: Offset(0, 4))],
        ),
        child: Material(
          color: Dl.lime,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? _manual : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 22, 0),
              child: SizedBox(
                height: 48,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  measuring
                      ? const SizedBox(
                          width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: Dl.ink))
                      : const Icon(Icons.photo_camera_outlined, size: 20, color: Dl.ink),
                  const SizedBox(width: 8),
                  Text(measuring ? t.camMeasuring : t.camTake,
                      style: dlTs(17, 22, weight: FontWeight.w700, color: Dl.ink)),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _panel(AppLocalizations t, AppState s, _Status st, EdgeInsets pad) {
    final target = _target(s);
    return Container(
      padding: EdgeInsets.fromLTRB(20, 48, 20, 12 + pad.bottom),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x000B1510), _bg],
          stops: [0, 0.28],
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          liveRegion: true,
          child: Column(children: [
            Text(st.title,
                textAlign: TextAlign.center,
                style: dlTs(20, 28, weight: FontWeight.w700, color: st.warn ? Dl.warnOnDark : Dl.lime)),
            if (st.body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(st.body,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: dlTs(16, 24, weight: FontWeight.w700, color: Colors.white)),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        for (var r = 0; r < 2; r++) ...[
          if (r > 0) const SizedBox(height: 6),
          Row(children: [
            for (var i = r * 5; i < r * 5 + 5; i++) ...[
              if (i > r * 5) const SizedBox(width: 6),
              Expanded(child: _Slot(shot: s.shots[i], current: i == target)),
            ],
          ]),
        ],
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text(st.hint, maxLines: 2, style: dlTs(14, 20, color: const Color(0xFFE6ECE7)))),
          if (s.takenCount > 0 && _retake == null)
            TextButton(
              onPressed: _openReview,
              style: TextButton.styleFrom(
                  foregroundColor: Dl.lime, padding: const EdgeInsets.only(left: 8), minimumSize: const Size(0, 44)),
              child: Text(t.camSeeReview, style: dlTs(15, 22, weight: FontWeight.w700, color: Dl.lime)),
            ),
        ]),
      ]),
    );
  }
}

/// One of the ten leaves in the bottom panel.
class _Slot extends StatelessWidget {
  final LeafShot? shot;
  final bool current;
  const _Slot({required this.shot, required this.current});

  @override
  Widget build(BuildContext context) {
    final x = shot;
    if (x != null && x.ok) {
      final v = x.lcc!;
      return Container(
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: LccMiniBar.panels[(v - 2).round().clamp(0, 3)],
          borderRadius: BorderRadius.circular(8),
          border: current ? Border.all(color: Dl.lime, width: 2) : null,
        ),
        child: Text(num1(context, v),
            style: dlTs(14, 18, weight: FontWeight.w700, color: Colors.white)
                .copyWith(shadows: const [Shadow(color: Color(0x80000000), blurRadius: 2, offset: Offset(0, 1))])),
      );
    }
    if (current) {
      return Container(
        height: 30,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Dl.lime, width: 2)),
      );
    }
    final failed = x != null;
    return SizedBox(
      height: 30,
      child: CustomPaint(
        painter: _Dashed(failed ? Dl.warnOnDark : _slotLine),
        child: failed
            ? Center(child: Text('!', style: dlTs(14, 18, weight: FontWeight.w700, color: Dl.warnOnDark)))
            : null,
      ),
    );
  }
}

/// Everything except the guide frame (for the blur and dimming).
class _Outside extends CustomClipper<Path> {
  final Rect frame;
  _Outside(this.frame);

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(14)));

  @override
  bool shouldReclip(_Outside old) => old.frame != frame;
}

/// Corner brackets, the dashed leaf-centre box and the line that runs
/// round the frame until the photo is taken.
class _GuidePainter extends CustomPainter {
  final Color color;
  final double progress;
  final Rect inner;
  _GuidePainter({required this.color, required this.progress, required this.inner});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    const l = 28.0, r = 10.0, inset = 2.0;
    final w = size.width, h = size.height;
    for (final (sx, sy) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
      final dx = sx == 0 ? 1.0 : -1.0, dy = sy == 0 ? 1.0 : -1.0;
      final cx = sx * w + dx * inset, cy = sy * h + dy * inset;
      canvas.drawPath(
        Path()
          ..moveTo(cx, cy + dy * l)
          ..lineTo(cx, cy + dy * r)
          ..quadraticBezierTo(cx, cy, cx + dx * r, cy)
          ..lineTo(cx + dx * l, cy),
        p,
      );
    }

    if (progress > 0) {
      final path = Path()
        ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(2), const Radius.circular(12)));
      final m = path.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(0, m.length * progress.clamp(0.0, 1.0)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    final dash = Paint()
      ..color = color.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final box = Path()..addRRect(RRect.fromRectAndRadius(inner, const Radius.circular(8)));
    for (final m in box.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) => old.color != color || old.progress != progress || old.inner != inner;
}

class _Dashed extends CustomPainter {
  final Color color;
  _Dashed(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), const Radius.circular(8)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, d + 3.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color;
}
