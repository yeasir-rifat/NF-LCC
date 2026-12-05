import 'dart:convert';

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

/// App-wide state, persisted with shared_preferences (offline, no login).
class AppState extends ChangeNotifier {
  static const _kLocale = 'locale', _kField = 'field', _kHistory = 'history';
  final SharedPreferences _prefs;

  Locale locale;
  FieldInfo? field;
  final List<Session> history;
  final List<double> currentReadings = [];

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

  void addReading(double v) {
    if (currentReadings.length < readingsPerField) currentReadings.add(v);
    notifyListeners();
  }

  void removeLastReading() {
    if (currentReadings.isNotEmpty) currentReadings.removeLast();
    notifyListeners();
  }

  void startSession() {
    currentReadings.clear();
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
