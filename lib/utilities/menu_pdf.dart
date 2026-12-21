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

  /// One page per day that has meals.
  Future<Uint8List> build(MealPlan plan, S s, String locale);
}

/// Classic restaurant menu: centered, thin rules, one page per day.
class ClassicMenuTemplate implements MenuPdfTemplate {
  @override
  String get id => 'classic';

  static const PdfColor _accent = PdfColor.fromInt(0xffb84623); // app brick color
  static const PdfColor _text = PdfColor.fromInt(0xff1e1108);
  static const PdfColor _muted = PdfColor.fromInt(0xff7a6a5e);

  @override
  Future<Uint8List> build(MealPlan plan, S s, String locale) async {
    final font = pw.Font.ttf(await rootBundle.load('fonts/google_fonts/Comfortaa-VariableFont_wght.ttf'));
    final logo = pw.MemoryImage((await rootBundle.load('assets/icons/splash_icon.png')).buffer.asUint8List());
    final DateFormat dayFormat = DateFormat('EEEE d MMMM y', locale);

    final pdf = pw.Document(title: plan.name);
    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 96, vertical: 88),
      theme: pw.ThemeData.withFont(base: font, bold: font),
      // the frame is drawn behind each page: a busy day can flow on two pages
      buildBackground: (context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 64, vertical: 56),
          child: pw.Container(decoration: pw.BoxDecoration(border: pw.Border.all(color: _accent, width: 1.2))),
        ),
      ),
    );

    int pages = 0;
    for (final day in plan.days) {
      final meals = plan.mealsOf(day).where((m) => m.dishes.isNotEmpty).toList();
      if (meals.isEmpty) continue;
      final String dayLabel = dayFormat.format(day);
      pages++;

      pdf.addPage(pw.MultiPage(
        pageTheme: pageTheme,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        build: (context) => [
          pw.Center(child: pw.Image(logo, height: 36)),
          pw.SizedBox(height: 12),
          pw.Center(
            child: pw.Text(plan.name, textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 26, color: _text, letterSpacing: 1.5)),
          ),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Text(dayLabel[0].toUpperCase() + dayLabel.substring(1),
                style: const pw.TextStyle(fontSize: 13, color: _muted)),
          ),
          _rule(),
          for (final meal in meals) ..._meal(meal, s),
        ],
      ));
    }

    if (pages == 0) {
      // nothing planned yet: a single page with the menu name
      pdf.addPage(pw.Page(
        pageTheme: pageTheme,
        build: (_) => pw.Center(child: pw.Text(plan.name, style: const pw.TextStyle(fontSize: 26))),
      ));
    }
    return pdf.save();
  }

  pw.Widget _rule() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 18),
    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
      pw.Container(width: 60, height: 0.8, color: _accent),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8),
        child: pw.Container(width: 5, height: 5, decoration: const pw.BoxDecoration(color: _accent, shape: pw.BoxShape.circle)),
      ),
      pw.Container(width: 60, height: 0.8, color: _accent),
    ]),
  );

  List<pw.Widget> _meal(PlannedMeal meal, S s) {
    final String label = meal.type == 'other' && meal.customLabel.isNotEmpty
        ? meal.customLabel
        : mealTypeLabel(s, meal.type);
    return [
      pw.Center(child: pw.Text(label.toUpperCase(), style: pw.TextStyle(fontSize: 15, color: _accent, letterSpacing: 3))),
      pw.SizedBox(height: 10),
      for (final (course, dishes) in dishesByCourse(s, meal.dishes)) ...[
        pw.Center(child: pw.Text(course, style: const pw.TextStyle(fontSize: 10, color: _muted))),
        pw.SizedBox(height: 2),
        for (final dish in dishes)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 2),
            child: pw.Column(
              children: [
                pw.Center(
                  child: pw.Text(dish.recipeName, textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 14, color: _text)),
                ),
                // chosen wine, under its dish
                if (dish.hasWine)
                  pw.Center(
                    child: pw.Text(dish.wineLabel, textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 10, color: _muted)),
                  ),
              ],
            ),
          ),
        pw.SizedBox(height: 8),
      ],
      _rule(),
    ];
  }
}
