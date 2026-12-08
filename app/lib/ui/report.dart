import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../state/files.dart';
import 'design.dart';
import 'format.dart';
import 'history_screen.dart';

/// Builds the history report as a PDF and saves it to Downloads.
///
/// PDF libraries cannot shape Bangla (conjuncts break), so each A4 page is
/// laid out with Flutter's own text engine, rendered to an image and placed
/// in the PDF.
Future<void> saveReport(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final s = AppScope.of(context);
  final locale = Localizations.localeOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final now = DateTime.now();

  try {
    final bytes = await buildReportPdf(locale: locale, field: s.field, sessions: s.history, now: now);
    String two(int v) => v.toString().padLeft(2, '0');
    final name = 'DLCC-report-${now.year}-${two(now.month)}-${two(now.day)}.pdf';
    final uri = await Files.saveToDownloads(name, 'application/pdf', bytes);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(t.reportSaved),
        action: uri == null
            ? null
            : SnackBarAction(label: t.openFile, onPressed: () => Files.open(uri, 'application/pdf')),
      ));
  } on Exception {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.reportFailed)));
  }
}

const _page = Size(595, 842); // A4 in points
const _ratio = 2.5; // ~180 dpi
const _firstPageRows = 11, _pageRows = 26;

Future<Uint8List> buildReportPdf({
  required Locale locale,
  required FieldInfo? field,
  required List<Session> sessions, // newest first
  required DateTime now,
}) async {
  final pages = await renderReportPages(locale: locale, field: field, sessions: sessions, now: now);
  final doc = pw.Document(title: 'DLCC report', creator: 'DLCC');
  for (final png in pages) {
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill),
    ));
  }
  return doc.save();
}

/// Each A4 page of the report as a PNG.
Future<List<Uint8List>> renderReportPages({
  required Locale locale,
  required FieldInfo? field,
  required List<Session> sessions, // newest first
  required DateTime now,
}) async {
  final rows = sessions.toList();
  final pages = <List<Session>>[rows.take(_firstPageRows).toList()];
  for (var i = _firstPageRows; i < rows.length; i += _pageRows) {
    pages.add(rows.sublist(i, math.min(i + _pageRows, rows.length)));
  }
  return [
    for (var i = 0; i < pages.length; i++)
      await _renderPng(
        Localizations(
          locale: locale,
          delegates: AppLocalizations.localizationsDelegates,
          child: _ReportPage(
            field: field,
            all: sessions,
            rows: pages[i],
            first: i == 0,
            pageNo: i + 1,
            pageCount: pages.length,
            now: now,
          ),
        ),
      ),
  ];
}

/// Lays out [child] off screen at A4 size and returns it as a PNG.
Future<Uint8List> _renderPng(Widget child) async {
  final boundary = RenderRepaintBoundary();
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(alignment: Alignment.center, child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(_page),
      physicalConstraints: BoxConstraints.tight(_page),
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final focus = FocusManager();
  final build = BuildOwner(focusManager: focus);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(data: const MediaQueryData(size: _page), child: child),
    ),
  ).attachToRenderTree(build);
  build.buildScope(root);
  build.finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  final image = await boundary.toImage(pixelRatio: _ratio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  focus.dispose();
  return data!.buffer.asUint8List();
}

class _ReportPage extends StatelessWidget {
  final FieldInfo? field;
  final List<Session> all; // newest first
  final List<Session> rows;
  final bool first;
  final int pageNo, pageCount;
  final DateTime now;
  const _ReportPage({
    required this.field,
    required this.all,
    required this.rows,
    required this.first,
    required this.pageNo,
    required this.pageCount,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final f = field;
    final thr = f == null ? 3.5 : threshold[f.method]!;
    final totalUrea = all
        .where((x) => x.status == AdviceStatus.applyUrea)
        .fold<double>(0, (a, x) => a + x.ureaKg);

    String status(AdviceStatus s) => switch (s) {
          AdviceStatus.applyUrea => t.applyUrea,
          AdviceStatus.noUrea => t.noUrea,
          AdviceStatus.tooEarly => t.tooEarly,
          AdviceStatus.stopBooting => t.stopBooting,
        };

    Widget cell(String text, {int flex = 1, bool bold = false, Color color = Dl.ink, TextAlign align = TextAlign.left}) =>
        Expanded(
          flex: flex,
          child: Text(text,
              textAlign: align,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: dlTs(10.5, 15, weight: bold ? FontWeight.w700 : FontWeight.w400, color: color)),
        );

    final header = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: const BoxDecoration(
        color: Dl.tint,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(children: [
        cell(t.reportDate, flex: 3, bold: true, color: Dl.primary),
        cell(t.averageLcc, flex: 2, bold: true, color: Dl.primary, align: TextAlign.right),
        cell(t.reportBelow, flex: 2, bold: true, color: Dl.primary, align: TextAlign.right),
        const SizedBox(width: 14),
        cell(t.reportAdvice, flex: 5, bold: true, color: Dl.primary),
        cell(t.reportUrea, flex: 2, bold: true, color: Dl.primary, align: TextAlign.right),
      ]),
    );

    return DefaultTextStyle(
      style: const TextStyle(fontFamily: Dl.font, fontFamilyFallback: Dl.fontFallback, color: Dl.ink),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(40, 36, 40, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('DLCC', style: dlTs(11, 14, weight: FontWeight.w700, color: Dl.leaf)),
                Text(t.reportTitle, style: dlTs(22, 30, weight: FontWeight.w700)),
              ]),
            ),
            Text(t.reportMade(date(context, now)), style: dlTs(10, 14, color: Dl.muted)),
          ]),
          const SizedBox(height: 12),
          if (first) ...[
            if (f != null) _FieldBox(field: f),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              decoration: BoxDecoration(
                border: Border.all(color: Dl.line),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(t.chartTitle, style: dlTs(12, 18, weight: FontWeight.w700))),
                  Text(t.limitValue(num1(context, thr)), style: dlTs(10, 14, color: Dl.muted)),
                ]),
                const SizedBox(height: 6),
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: TrendChartPainter(
                      points: all.take(12).toList().reversed.toList(),
                      threshold: thr,
                      digits: (s) => digits(context, s),
                      num1: (v) => num1(context, v),
                      dateLabel: (d) => dayMonthShort(context, d),
                      lastLabel: num1(context, all.first.average),
                      zoneLabel: t.ureaZone,
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Text(t.allReadings, style: dlTs(13, 20, weight: FontWeight.w700))),
              Text(t.reportTotalUrea(num2(context, totalUrea)),
                  style: dlTs(11, 16, weight: FontWeight.w700, color: Dl.act)),
            ]),
            const SizedBox(height: 6),
          ],
          header,
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: i.isOdd ? const Color(0xFFFAF9F5) : Colors.white,
                border: const Border(
                    left: BorderSide(color: Dl.line), right: BorderSide(color: Dl.line), bottom: BorderSide(color: Dl.line)),
              ),
              child: Row(children: [
                cell(date(context, rows[i].date), flex: 3),
                cell(num1(context, rows[i].average), flex: 2, bold: true, align: TextAlign.right),
                cell(
                    digits(context,
                        '${rows[i].readings.where((r) => r < thr).length}/${rows[i].readings.length}'),
                    flex: 2,
                    align: TextAlign.right),
                const SizedBox(width: 14),
                cell(status(rows[i].status),
                    flex: 5, color: rows[i].status == AdviceStatus.applyUrea ? Dl.actInk : Dl.primary),
                cell(rows[i].status == AdviceStatus.applyUrea ? num2(context, rows[i].ureaKg) : digits(context, '0'),
                    flex: 2, bold: true, align: TextAlign.right),
              ]),
            ),
          const Spacer(),
          Row(children: [
            Expanded(child: Text(t.reportFooter, style: dlTs(9, 12, color: Dl.muted))),
            Text(digits(context, '$pageNo/$pageCount'), style: dlTs(9, 12, color: Dl.muted)),
          ]),
        ]),
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  final FieldInfo field;
  const _FieldBox({required this.field});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final f = field;
    final transplanted = f.method == Method.transplanted;
    Widget line(String label, String value) => Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(children: [
            SizedBox(width: 130, child: Text(label, style: dlTs(10.5, 15, color: Dl.muted))),
            Expanded(child: Text(value, style: dlTs(10.5, 15, weight: FontWeight.w700))),
          ]),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Dl.ground, borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(f.name ?? t.myField, style: dlTs(15, 22, weight: FontWeight.w700)),
        line(t.season, f.season == Season.aman ? t.aman : t.boro),
        line(t.method, transplanted ? t.transplanted : t.directSeededShort),
        line(transplanted ? t.plantingDateTransplanted : t.plantingDateDirect, date(context, f.plantingDate)),
        line(t.fieldArea, '${num2(context, f.areaInUnit)} ${areaUnitLabel(t, f.areaUnit)}'),
        if (f.variety != null) line(t.variety, f.variety!),
      ]),
    );
  }
}
