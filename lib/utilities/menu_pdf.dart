import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../generated/l10n.dart';
import '../models/meal_plan_model.dart';
import '../widgets/meal_plan_widgets/meal_plan_labels.dart';

/// A visual style for the restaurant-like menu PDF. New styles (including,
/// later, AI generated ones) only need to implement this.
abstract class MenuPdfTemplate {
  String get id;

  Future<Uint8List> build(MealPlan plan, S s, String locale);
}

/// Font, logo, colors and frame shared by the templates. A5 portrait.
abstract class _MenuPdfBase implements MenuPdfTemplate {
  static const PdfColor accent = PdfColor.fromInt(0xffb84623); // app brick color
  static const PdfColor text = PdfColor.fromInt(0xff1e1108);
  static const PdfColor muted = PdfColor.fromInt(0xff7a6a5e);
  static const PdfPageFormat format = PdfPageFormat.a5;

  late pw.Font font;
  late pw.MemoryImage logo;

  Future<void> loadAssets() async {
    font = pw.Font.ttf(await rootBundle.load('fonts/google_fonts/Comfortaa-VariableFont_wght.ttf'));
    logo = pw.MemoryImage((await rootBundle.load('assets/icons/splash_icon.png')).buffer.asUint8List());
  }

  /// [frameInset]: frame distance to the paper edge; [margin]: text distance.
  /// The frame is drawn behind each page: a long content flows on more pages.
  pw.PageTheme pageTheme({required double frameInset, required double margin}) => pw.PageTheme(
    pageFormat: format,
    margin: pw.EdgeInsets.all(margin),
    theme: pw.ThemeData.withFont(base: font, bold: font),
    buildBackground: (context) => pw.FullPage(
      ignoreMargins: true,
      child: pw.Padding(
        padding: pw.EdgeInsets.all(frameInset),
        child: pw.Container(decoration: pw.BoxDecoration(border: pw.Border.all(color: accent, width: .9))),
      ),
    ),
  );

  pw.Widget rule({double vertical = 12, double width = 42}) => pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: vertical),
    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
      pw.Container(width: width, height: .6, color: accent),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6),
        child: pw.Container(width: 3.5, height: 3.5, decoration: const pw.BoxDecoration(color: accent, shape: pw.BoxShape.circle)),
      ),
      pw.Container(width: width, height: .6, color: accent),
    ]),
  );

  static String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String mealName(S s, PlannedMeal meal) =>
      meal.type == 'other' && meal.customLabel.isNotEmpty ? meal.customLabel : mealTypeLabel(s, meal.type);

  /// Days that have at least one dish, with those meals.
  static List<(DateTime, List<PlannedMeal>)> plannedDays(MealPlan plan) => [
    for (final day in plan.days)
      if (plan.mealsOf(day).any((m) => m.dishes.isNotEmpty))
        (day, plan.mealsOf(day).where((m) => m.dishes.isNotEmpty).toList()),
  ];

  /// Nothing planned yet: a single page with the menu name.
  void addEmptyPage(pw.Document pdf, MealPlan plan) => pdf.addPage(pw.Page(
    pageTheme: pageTheme(frameInset: 40, margin: 64),
    build: (_) => pw.Center(child: pw.Text(plan.name, style: const pw.TextStyle(fontSize: 20, color: text))),
  ));
}

/// Classic restaurant menu: centered, thin rules, one page per day.
class ClassicMenuTemplate extends _MenuPdfBase {
  @override
  String get id => 'classic';

  @override
  Future<Uint8List> build(MealPlan plan, S s, String locale) async {
    await loadAssets();
    final DateFormat dayFormat = DateFormat('EEEE d MMMM y', locale);
    final pdf = pw.Document(title: plan.name);
    final theme = pageTheme(frameInset: 40, margin: 64);

    final days = _MenuPdfBase.plannedDays(plan);
    for (final (day, meals) in days) {
      pdf.addPage(pw.MultiPage(
        pageTheme: theme,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        build: (context) => [
          pw.Center(child: pw.Image(logo, height: 26)),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(plan.name, textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 19, color: _MenuPdfBase.text, letterSpacing: 1.1)),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(_MenuPdfBase.capitalize(dayFormat.format(day)),
                style: const pw.TextStyle(fontSize: 9.5, color: _MenuPdfBase.muted)),
          ),
          rule(),
          for (final meal in meals) ..._meal(meal, s),
        ],
      ));
    }
    if (days.isEmpty) addEmptyPage(pdf, plan);
    return pdf.save();
  }

  List<pw.Widget> _meal(PlannedMeal meal, S s) => [
    pw.Center(
      child: pw.Text(_MenuPdfBase.mealName(s, meal).toUpperCase(),
          style: const pw.TextStyle(fontSize: 11, color: _MenuPdfBase.accent, letterSpacing: 2.2)),
    ),
    pw.SizedBox(height: 7),
    for (final (course, dishes) in dishesByCourse(s, meal.dishes)) ...[
      pw.Center(child: pw.Text(course, style: const pw.TextStyle(fontSize: 7.5, color: _MenuPdfBase.muted))),
      pw.SizedBox(height: 1.5),
      for (final dish in dishes)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 1.5),
          child: pw.Column(
            children: [
              pw.Center(
                child: pw.Text(dish.recipeName, textAlign: pw.TextAlign.center,
                    style: const pw.TextStyle(fontSize: 10.5, color: _MenuPdfBase.text)),
              ),
              // chosen wine, under its dish
              if (dish.hasWine)
                pw.Center(
                  child: pw.Text(dish.wineLabel, textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 7.5, color: _MenuPdfBase.muted)),
                ),
            ],
          ),
        ),
      pw.SizedBox(height: 6),
    ],
    rule(),
  ];
}

/// Dense menu: every day on one page when possible (a week on the fridge),
/// days in two columns, no course titles. The largest text size that fits on
/// one page is used; beyond the smallest one, it flows on more pages.
class CompactMenuTemplate extends _MenuPdfBase {
  @override
  String get id => 'compact';

  /// largest first: a light week is printed bigger
  static const List<double> _scales = [1.15, 1, .9, .8, .72, .65];

  @override
  Future<Uint8List> build(MealPlan plan, S s, String locale) async {
    await loadAssets();
    final days = _MenuPdfBase.plannedDays(plan);
    if (days.isEmpty) {
      final pdf = pw.Document(title: plan.name);
      addEmptyPage(pdf, plan);
      return pdf.save();
    }
    Uint8List? bytes;
    for (final scale in _scales) {
      final pdf = _document(plan, days, s, locale, scale);
      bytes = await pdf.save();
      if (pdf.document.pdfPageList.pages.length <= 1) break;
    }
    return bytes!;
  }

  pw.Document _document(MealPlan plan, List<(DateTime, List<PlannedMeal>)> days, S s, String locale, double k) {
    final pdf = pw.Document(title: plan.name);
    final DateFormat dayFormat = DateFormat('EEEE d', locale);
    final DateFormat dateFormat = DateFormat('d MMMM y', locale);
    final String period = plan.startDate == plan.endDate
        ? dateFormat.format(keyToDate(plan.startDate))
        : s.menu_pdf_period(dateFormat.format(keyToDate(plan.startDate)), dateFormat.format(keyToDate(plan.endDate)));
    // a single day keeps the whole width
    final int columns = days.length == 1 ? 1 : 2;

    pdf.addPage(pw.MultiPage(
      pageTheme: pageTheme(frameInset: 18, margin: 30),
      build: (context) => [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Image(logo, height: 20 * k),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(plan.name, style: pw.TextStyle(fontSize: 14 * k, color: _MenuPdfBase.text, letterSpacing: .8)),
                  pw.Text(period, style: pw.TextStyle(fontSize: 7.5 * k, color: _MenuPdfBase.muted)),
                ],
              ),
            ),
          ],
        ),
        pw.Container(margin: pw.EdgeInsets.only(top: 8 * k, bottom: 12 * k), height: .6, color: _MenuPdfBase.accent),
        // rows of days: a page break can only fall between two rows
        for (int i = 0; i < days.length; i += columns)
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: 16 * k),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (int j = i; j < i + columns; j++) ...[
                  if (j > i) pw.SizedBox(width: 16),
                  pw.Expanded(
                    child: j < days.length ? _day(days[j].$1, days[j].$2, dayFormat, s, k) : pw.SizedBox(),
                  ),
                ],
              ],
            ),
          ),
      ],
    ));
    return pdf;
  }

  pw.Widget _day(DateTime day, List<PlannedMeal> meals, DateFormat dayFormat, S s, double k) => pw.Container(
    padding: pw.EdgeInsets.only(left: 6 * k),
    decoration: const pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: _MenuPdfBase.accent, width: 1.2))),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(_MenuPdfBase.capitalize(dayFormat.format(day)),
            style: pw.TextStyle(fontSize: 10 * k, color: _MenuPdfBase.text, fontWeight: pw.FontWeight.bold)),
        for (final meal in meals) ...[
          pw.SizedBox(height: 7 * k),
          pw.Text(_MenuPdfBase.mealName(s, meal).toUpperCase(),
              style: pw.TextStyle(fontSize: 6.5 * k, color: _MenuPdfBase.accent, letterSpacing: 1.2)),
          pw.SizedBox(height: 1.5 * k),
          // in course order, without the course titles
          for (final (_, dishes) in dishesByCourse(s, meal.dishes))
            for (final dish in dishes) ...[
              pw.Text(dish.recipeName, style: pw.TextStyle(fontSize: 8.5 * k, color: _MenuPdfBase.text)),
              if (dish.hasWine)
                pw.Text(dish.wineLabel, style: pw.TextStyle(fontSize: 6.5 * k, color: _MenuPdfBase.muted)),
            ],
        ],
      ],
    ),
  );
}
