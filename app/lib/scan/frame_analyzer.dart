// Runs the frame checks on a background isolate so the camera preview and
// the screen stay smooth on low-end phones. One frame at a time: frames
// that arrive while one is being checked are dropped.
import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../core/frame_quality.dart';
import '../core/leaf_color.dart';
import 'frame_data.dart';
import 'guide_mapping.dart';
import 'leaf_photo.dart';

/// One frame to check. Rects are in the frame's own pixels.
class AnalysisJob {
  final FrameData frame;

  /// The whole guide frame: sharpness, motion and the photo.
  final Roi frameRoi;

  /// The dashed leaf-centre box: the colour.
  final Roi colourRoi;
  final int sensorOrientation;
  const AnalysisJob(this.frame, this.frameRoi, this.colourRoi, this.sensorOrientation);
}

/// The checks themselves, the same on the isolate and inline.
class _Core {
  List<double>? _prevGrid;
  AnalysisJob? _last;

  FrameQuality analyze(AnalysisJob j) {
    const step = 2;
    final rgb = frameToRgb(j.frame, step: step);
    final luma = lumaCrop(j.frame, j.frameRoi, step: 2);
    final q = assessFrame(rgb: rgb, colourRoi: scaleRoi(j.colourRoi, step), luma: luma, prevGrid: _prevGrid);
    _prevGrid = q.grid;
    _last = j;
    return q;
  }

  /// Upright photo of the guide frame of the last checked frame.
  Uint8List? photo() {
    final j = _last;
    if (j == null) return null;
    const step = 2;
    final rgb = frameToRgb(j.frame, step: step);
    final crop = scaleRoi(growRoi(j.frameRoi, 1.15, j.frame.width, j.frame.height), step);
    return leafPhotoBmp(rgb, sensorOrientation: j.sensorOrientation, crop: crop);
  }

  void reset() => _prevGrid = null;
}

/// The checks failed on a frame (or did not answer in time).
class AnalysisError implements Exception {
  final String message;
  const AnalysisError(this.message);
  @override
  String toString() => message;
}

class _Failure {
  final String message;
  const _Failure(this.message);
}

abstract class FrameAnalyzer {
  /// Checks [job], or returns null at once if a frame is still being checked.
  Future<FrameQuality?> analyze(AnalysisJob job);

  /// Photo of the last checked frame.
  Future<Uint8List?> photo();

  /// Forget the previous frame (no motion measured against it).
  void reset();
  void dispose();

  /// Background isolate; falls back to [inline] where isolates are not available.
  static Future<FrameAnalyzer> start() async {
    try {
      return await _IsolateAnalyzer.spawn();
    } on Object {
      return inline();
    }
  }

  /// Same checks on the calling isolate (tests, fallback).
  static FrameAnalyzer inline() => _InlineAnalyzer();
}

class _InlineAnalyzer implements FrameAnalyzer {
  final _core = _Core();
  @override
  Future<FrameQuality?> analyze(AnalysisJob job) async => _core.analyze(job);
  @override
  Future<Uint8List?> photo() async => _core.photo();
  @override
  void reset() => _core.reset();
  @override
  void dispose() {}
}

class _IsolateAnalyzer implements FrameAnalyzer {
  final Isolate _isolate;
  final SendPort _send;
  final ReceivePort _receive;
  final _pending = <int, Completer<Object?>>{};
  var _nextId = 0;
  var _busy = false;
  static const _timeout = Duration(seconds: 3);

  _IsolateAnalyzer(this._isolate, this._send, this._receive) {
    _receive.listen((m) {
      final (id, result) = m as (int, Object?);
      _pending.remove(id)?.complete(result);
    });
  }

  static Future<_IsolateAnalyzer> spawn() async {
    final hello = ReceivePort();
    final isolate = await Isolate.spawn(_main, hello.sendPort, debugName: 'leaf-checks');
    final send = await hello.first as SendPort;
    final receive = ReceivePort();
    send.send(receive.sendPort);
    return _IsolateAnalyzer(isolate, send, receive);
  }

  static void _main(SendPort reply) {
    final inbox = ReceivePort();
    reply.send(inbox.sendPort);
    final core = _Core();
    SendPort? out;
    inbox.listen((m) {
      if (m is SendPort) {
        out = m;
        return;
      }
      final (id, kind, job) = m as (int, String, AnalysisJob?);
      Object? result;
      try {
        result = switch (kind) {
          'analyze' => core.analyze(job!),
          'photo' => core.photo(),
          _ => () {
              core.reset();
              return null;
            }(),
        };
      } on Object catch (e) {
        // An uncaught error would end the isolate and every later frame
        // would wait for ever: report it and keep going.
        result = _Failure('$e');
      }
      out?.send((id, result));
    });
  }

  Future<Object?> _ask(String kind, [AnalysisJob? job]) async {
    final id = _nextId++;
    final c = _pending[id] = Completer<Object?>();
    _send.send((id, kind, job));
    try {
      final r = await c.future.timeout(_timeout);
      if (r is _Failure) throw AnalysisError(r.message);
      return r;
    } on TimeoutException {
      _pending.remove(id);
      throw const AnalysisError('no answer from the checks');
    }
  }

  @override
  Future<FrameQuality?> analyze(AnalysisJob job) async {
    if (_busy) return null;
    _busy = true;
    try {
      return await _ask('analyze', job) as FrameQuality?;
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Uint8List?> photo() async => await _ask('photo') as Uint8List?;

  @override
  void reset() => _ask('reset').ignore();

  @override
  void dispose() {
    _receive.close();
    _isolate.kill(priority: Isolate.immediate);
    for (final c in _pending.values) {
      if (!c.isCompleted) c.complete(null);
    }
    _pending.clear();
  }
}
