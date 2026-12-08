import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/urea_advice.dart';

class Session {
  final DateTime date;
  final List<double> readings;
  final AdviceStatus status;
  final double ureaKg;
  final DateTime? nextMeasure;
  const Session(this.date, this.readings, this.status, this.ureaKg, this.nextMeasure);

  double get average => readings.isEmpty ? 0 : readings.reduce((a, b) => a + b) / readings.length;

  Map<String, Object?> toJson() => {
        'date': date.toIso8601String(),
        'readings': readings,
        'status': status.name,
        'ureaKg': ureaKg,
        'nextMeasure': nextMeasure?.toIso8601String(),
      };

  factory Session.fromJson(Map<String, Object?> j) => Session(
        DateTime.parse(j['date'] as String),
        [for (final r in j['readings'] as List) (r as num).toDouble()],
        AdviceStatus.values.byName(j['status'] as String),
        (j['ureaKg'] as num).toDouble(),
        j['nextMeasure'] == null ? null : DateTime.parse(j['nextMeasure'] as String),
      );
}

/// Why a leaf could not be measured; it is marked for a retake.
enum LeafProblem { leafSmall, glare, dark, far, ambiguous, blurry }

/// One leaf of the current measurement: an LCC value, or a [problem].
/// [photo] is a small BMP kept in memory only, for the review screen.
class LeafShot {
  final double? lcc;
  final LeafProblem? problem;
  final Uint8List? photo;
  const LeafShot.ok(double this.lcc, {this.photo}) : problem = null;
  const LeafShot.failed(LeafProblem this.problem, {this.photo}) : lcc = null;
  bool get ok => lcc != null;
}

/// App-wide state, persisted with shared_preferences (offline, no login).
class AppState extends ChangeNotifier {
  static const _kLocale = 'locale', _kField = 'field', _kHistory = 'history';
  final SharedPreferences _prefs;

  Locale locale;
  FieldInfo? field;
  final List<Session> history;
  /// Leaves of the measurement in progress, by position; null = not taken yet.
  final List<LeafShot?> shots = List.filled(readingsPerField, null);
  final List<int> _takenOrder = [];

  AppState._(this._prefs, this.locale, this.field, this.history);

  static Future<AppState> load() async {
    final p = await SharedPreferences.getInstance();
    final fieldJson = p.getString(_kField);
    final hist = p.getString(_kHistory);
    return AppState._(
      p,
      Locale(p.getString(_kLocale) ?? 'bn'),
      fieldJson == null ? null : FieldInfo.fromJson(jsonDecode(fieldJson) as Map<String, Object?>),
      hist == null
          ? []
          : [for (final s in jsonDecode(hist) as List) Session.fromJson(s as Map<String, Object?>)],
    );
  }

  bool get isBangla => locale.languageCode == 'bn';

  void toggleLocale() {
    locale = Locale(isBangla ? 'en' : 'bn');
    _prefs.setString(_kLocale, locale.languageCode);
    notifyListeners();
  }

  void saveField(FieldInfo f) {
    field = f;
    _prefs.setString(_kField, jsonEncode(f.toJson()));
    notifyListeners();
  }

  /// Measured LCC values, in leaf order (failed and missing leaves left out).
  List<double> get currentReadings => [for (final x in shots) if (x != null && x.ok) x.lcc!];

  /// First leaf not taken yet, or null when all are taken.
  int? get nextSlot {
    final i = shots.indexWhere((x) => x == null);
    return i < 0 ? null : i;
  }

  int get takenCount => shots.where((x) => x != null).length;
  bool get allTaken => takenCount == readingsPerField;
  bool get allOk => shots.every((x) => x != null && x.ok);

  void setShot(int i, LeafShot shot) {
    shots[i] = shot;
    _takenOrder
      ..remove(i)
      ..add(i);
    notifyListeners();
  }

  /// Records a value for the next leaf (tests and screenshots).
  void addReading(double v) {
    final i = nextSlot;
    if (i != null) setShot(i, LeafShot.ok(v));
  }

  /// Undoes the leaf taken last.
  void removeLastShot() {
    if (_takenOrder.isEmpty) return;
    shots[_takenOrder.removeLast()] = null;
    notifyListeners();
  }

  void startSession() {
    shots.fillRange(0, shots.length, null);
    _takenOrder.clear();
    notifyListeners();
  }

  UreaAdvice finishSession(DateTime now) {
    final a = advise(field!, List.of(currentReadings), now);
    history.insert(0, Session(now, List.of(currentReadings), a.status, a.ureaKg, a.nextMeasure));
    _prefs.setString(_kHistory, jsonEncode([for (final s in history) s.toJson()]));
    notifyListeners();
    return a;
  }
}

/// Gives widgets access to [AppState] and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
