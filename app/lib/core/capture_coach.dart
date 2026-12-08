// Decides when to take the leaf on its own: waits until the frame is good
// and the phone is still, takes a short burst, and then waits for the
// farmer to move to the next plant so the same leaf is not counted twice.
import 'frame_quality.dart';
import 'lcc_match.dart';

enum CoachPhase { aiming, capturing }

sealed class CoachEvent {
  const CoachEvent();
}

/// A leaf was measured.
class LeafDone extends CoachEvent {
  final double lcc;
  const LeafDone(this.lcc);
}

/// A leaf could not be measured; it is marked for a retake.
class LeafFailed extends CoachEvent {
  final Check why;
  const LeafFailed(this.why);
}

/// The farmer pressed the button but there was no leaf in the frame.
class NoLeafToTake extends CoachEvent {
  const NoLeafToTake();
}

class CaptureCoach {
  final int framesPerLeaf;

  /// How long the picture must stay good before the photo is taken.
  final Duration steadyFor;

  /// A message must last this long before it is shown (no flicker).
  final Duration hold;

  /// Bad frames tolerated during a burst before giving up.
  final int maxBadFrames;

  CaptureCoach({
    this.framesPerLeaf = 5,
    this.steadyFor = const Duration(milliseconds: 700),
    this.hold = const Duration(milliseconds: 450),
    this.maxBadFrames = 4,
  });

  CoachPhase phase = CoachPhase.aiming;

  /// Burst started by the farmer's button rather than on its own.
  bool manual = false;

  /// False right after a leaf: wait for the next plant.
  bool armed = true;

  /// Message on screen (steadied by [hold]).
  Check? shown;

  /// 0..1: how close the photo is (steady wait, then the burst).
  double progress = 0;

  DateTime? _steadySince;
  Check? _candidate;
  DateTime? _candidateSince;
  final List<double> _values = [];
  final List<Check> _bad = [];

  bool get waitingForNextLeaf => !armed && phase == CoachPhase.aiming;

  /// Starts a burst now (the "take photo" button).
  void startManual() {
    _startBurst(manual: true);
  }

  /// Back to aiming, ready for a leaf (e.g. a retake was chosen).
  void reset() {
    phase = CoachPhase.aiming;
    manual = false;
    armed = true;
    progress = 0;
    _steadySince = null;
    _values.clear();
    _bad.clear();
  }

  void _startBurst({required bool manual}) {
    phase = CoachPhase.capturing;
    this.manual = manual;
    _values.clear();
    _bad.clear();
    progress = manual ? 0 : 0.5;
  }

  void _show(Check c, DateTime now) {
    if (shown == null || c == shown) {
      shown = c;
      _candidate = null;
      return;
    }
    if (c != _candidate) {
      _candidate = c;
      _candidateSince = now;
    } else if (now.difference(_candidateSince!) >= hold) {
      shown = c;
      _candidate = null;
    }
  }

  CoachEvent? onFrame(FrameQuality q, DateTime now) {
    _show(q.check, now);
    if (phase == CoachPhase.capturing) return _burstFrame(q);

    // Aiming. After a leaf, wait until the leaf leaves the frame or the
    // picture changes a lot (the farmer moved to the next plant).
    if (!armed && (q.check == Check.noLeaf || q.motion >= ScanTuning.nextLeafMotion)) {
      armed = true;
    }
    if (armed && q.check.usable) {
      _steadySince ??= now;
      final t = now.difference(_steadySince!);
      progress = 0.5 * (t.inMilliseconds / steadyFor.inMilliseconds).clamp(0.0, 1.0);
      if (t >= steadyFor) _startBurst(manual: false);
    } else {
      _steadySince = null;
      progress = 0;
    }
    return null;
  }

  CoachEvent? _burstFrame(FrameQuality q) {
    // A few bad frames are skipped (pressing the button shakes the phone).
    if (q.check == Check.ok) {
      _values.add(q.lcc!);
    } else {
      _bad.add(q.check);
    }
    progress = manual
        ? _values.length / framesPerLeaf
        : 0.5 + 0.5 * _values.length / framesPerLeaf;

    if (_values.length >= framesPerLeaf) {
      final v = medianOfFrames(_values);
      _finish();
      return LeafDone(v);
    }
    if (_bad.length >= maxBadFrames) {
      final why = mostCommon(_bad);
      final wasManual = manual;
      if (!wasManual && !why.usable) {
        // Automatic burst spoiled (light, movement...): just keep aiming.
        phase = CoachPhase.aiming;
        progress = 0;
        _steadySince = null;
        return null;
      }
      if (why == Check.noLeaf) {
        phase = CoachPhase.aiming;
        manual = false;
        progress = 0;
        return const NoLeafToTake();
      }
      _finish();
      return LeafFailed(why);
    }
    return null;
  }

  void _finish() {
    phase = CoachPhase.aiming;
    manual = false;
    armed = false;
    progress = 0;
    _steadySince = null;
  }
}
