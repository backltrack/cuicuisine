import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../themes/colors.dart';
import '../../utilities/diet_constraints.dart';
import '../../utilities/recipe_import_parser.dart';
import '../core_widgets/my_text_field.dart';
import '../core_widgets/neutral_style.dart';

String dietLabel(S s, String diet) => switch (diet) {
  'vegetarian' => s.diet_vegetarian,
  'vegan' => s.diet_vegan,
  'no_chili' => s.diet_no_chili,
  'no_cheese' => s.diet_no_cheese,
  'no_seafood' => s.diet_no_seafood,
  'no_mushroom' => s.diet_no_mushroom,
  'no_peanut' => s.diet_no_peanut,
  _ => diet,
};

/// Label of a broken constraint: a diet, or "Sans coriandre".
String violationLabel(S s, DietViolation v) => v.diet != null ? dietLabel(s, v.diet!) : s.diet_without(v.excluded!);

/// All the labels of [constraints], diets first.
List<String> constraintLabels(S s, DietConstraints constraints) => [
  for (final d in constraints.diets) dietLabel(s, d),
  for (final e in constraints.excluded) s.diet_without(e),
];

/// Icon of a diet ("no ..." ones crossed out); null [diet]: custom excluded ingredient.
class DietIcon extends StatelessWidget {
  final String? diet;
  final double size;
  final Color? color;

  const DietIcon({super.key, this.diet, this.size = 16, this.color});

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? neutralTextColor(context);
    final Widget base = switch (diet) {
      'vegetarian' => FaIcon(FontAwesomeIcons.carrot, size: size * .9, color: c),
      'vegan' => FaIcon(FontAwesomeIcons.leaf, size: size * .9, color: c),
      'no_chili' => FaIcon(FontAwesomeIcons.pepperHot, size: size * .8, color: c),
      'no_cheese' => FaIcon(FontAwesomeIcons.cheese, size: size * .8, color: c),
      'no_seafood' => FaIcon(FontAwesomeIcons.fish, size: size * .8, color: c),
      'no_mushroom' => CustomPaint(size: Size.square(size * .85), painter: _MushroomPainter(c)),
      'no_peanut' => CustomPaint(size: Size.square(size * .85), painter: _PeanutPainter(c)),
      _ => FaIcon(FontAwesomeIcons.ban, size: size * .85, color: c),
    };
    final bool crossed = diet != null && diet!.startsWith('no_');
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          base,
          if (crossed)
            CustomPaint(size: Size.square(size), painter: _SlashPainter(c, Theme.of(context).cardColor)),
        ],
      ),
    );
  }
}

class _SlashPainter extends CustomPainter {
  final Color color;
  final Color gap;

  _SlashPainter(this.color, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset a = Offset(size.width * .1, size.height * .1);
    final Offset b = Offset(size.width * .9, size.height * .9);
    canvas.drawLine(a, b, Paint()..color = gap..strokeWidth = size.width * .2..strokeCap = StrokeCap.round);
    canvas.drawLine(a, b, Paint()..color = color..strokeWidth = size.width * .09..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_SlashPainter old) => old.color != color || old.gap != gap;
}

/// Cap and stem (Font Awesome has no free mushroom).
class _MushroomPainter extends CustomPainter {
  final Color color;

  _MushroomPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final double w = size.width, h = size.height;
    final cap = Path()
      ..addArc(Rect.fromLTWH(0, h * .08, w, h * .9), math.pi, math.pi)
      ..close();
    canvas.drawPath(cap, paint);
    canvas.drawRRect(
      RRect.fromLTRBR(w * .34, h * .5, w * .66, h * .98, Radius.circular(w * .1)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_MushroomPainter old) => old.color != color;
}

/// Two overlapping lobes, tilted (Font Awesome has no free peanut).
class _PeanutPainter extends CustomPainter {
  final Color color;

  _PeanutPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final double w = size.width;
    canvas.drawCircle(Offset(w * .35, size.height * .65), w * .3, paint);
    canvas.drawCircle(Offset(w * .66, size.height * .34), w * .27, paint);
  }

  @override
  bool shouldRepaint(_PeanutPainter old) => old.color != color;
}

/// Read-only chips of constraints (icon + label).
class DietChips extends StatelessWidget {
  final DietConstraints constraints;

  const DietChips({super.key, required this.constraints});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final Color text = neutralTextColor(context);
    Widget chip(String? diet, String label) => Chip(
      avatar: DietIcon(diet: diet, size: 18, color: text),
      label: Text(label),
      labelStyle: TextStyle(color: text),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: text.withValues(alpha: .25)),
      visualDensity: VisualDensity.compact,
    );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final d in constraints.diets) chip(d, dietLabel(s, d)),
        for (final e in constraints.excluded) chip(null, s.diet_without(e)),
      ],
    );
  }
}

/// Small icons of constraints, e.g. next to a meal's name.
class DietIconsRow extends StatelessWidget {
  final DietConstraints constraints;
  final double size;
  final Color? color;

  const DietIconsRow({super.key, required this.constraints, this.size = 16, this.color});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Tooltip(
      message: constraintLabels(s, constraints).join(' · '),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final d in constraints.diets)
            Padding(padding: const EdgeInsets.only(right: 4), child: DietIcon(diet: d, size: size, color: color)),
          if (constraints.excluded.isNotEmpty)
            Padding(padding: const EdgeInsets.only(right: 4), child: DietIcon(size: size, color: color)),
        ],
      ),
    );
  }
}

/// Edits diets and custom excluded ingredients. Pops with the new constraints.
Future<DietConstraints?> showDietEditor(
  BuildContext context, {
  required String title,
  String? help,
  required DietConstraints initial,
}) => showDialog<DietConstraints>(
  context: context,
  builder: (_) => _DietEditorDialog(title: title, help: help, initial: initial),
);

class _DietEditorDialog extends StatefulWidget {
  final String title;
  final String? help;
  final DietConstraints initial;

  const _DietEditorDialog({required this.title, required this.help, required this.initial});

  @override
  State<_DietEditorDialog> createState() => _DietEditorDialogState();
}

class _DietEditorDialogState extends State<_DietEditorDialog> {
  late final Set<String> _diets = {...widget.initial.diets};
  late final List<String> _excluded = [...widget.initial.excluded];
  final TextEditingController _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _addCustom() {
    final String name = _custom.text.trim();
    if (name.isEmpty) return;
    final String normalized = RecipeImportParser.normalizeName(name);
    setState(() {
      if (normalized.isNotEmpty && !_excluded.any((e) => RecipeImportParser.normalizeName(e) == normalized)) {
        _excluded.add(name);
      }
      _custom.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final Color text = neutralTextColor(context);

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.help != null) ...[
                Text(widget.help!, style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
              ],
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final diet in dietKeys)
                    FilterChip(
                      showCheckmark: false,
                      avatar: DietIcon(diet: diet, size: 18, color: text),
                      label: Text(dietLabel(s, diet)),
                      labelStyle: TextStyle(color: text, fontWeight: _diets.contains(diet) ? FontWeight.bold : FontWeight.normal),
                      selected: _diets.contains(diet),
                      selectedColor: text.withValues(alpha: .18),
                      side: BorderSide(color: text.withValues(alpha: _diets.contains(diet) ? .6 : .25)),
                      onSelected: (v) => setState(() => v ? _diets.add(diet) : _diets.remove(diet)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_excluded.isNotEmpty) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final e in _excluded)
                      InputChip(
                        avatar: DietIcon(size: 18, color: text),
                        label: Text(s.diet_without(e)),
                        labelStyle: TextStyle(color: text, fontWeight: FontWeight.bold),
                        backgroundColor: text.withValues(alpha: .18),
                        side: BorderSide(color: text.withValues(alpha: .6)),
                        deleteIconColor: text,
                        onDeleted: () => setState(() => _excluded.remove(e)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              MyTextField(
                label: s.diet_custom_label,
                textEditingController: _custom,
                textCapitalization: TextCapitalization.none,
                suffixIcon: FontAwesomeIcons.plus,
                suffixIconTooltip: s.diet_custom_add,
                onSuffixIconPressed: _addCustom,
                onSubmit: _addCustom,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(
          onPressed: () {
            _addCustom(); // typed but not added yet
            Navigator.pop(
              context,
              DietConstraints(diets: [for (final d in dietKeys) if (_diets.contains(d)) d], excluded: [..._excluded]),
            );
          },
          child: Text(s.common_save),
        ),
      ],
    );
  }
}

/// "Végétarien : lardons, jambon · Sans coriandre : coriandre", in warning
/// color; tap for the details and why it is only a hint.
class DietWarning extends StatelessWidget {
  final List<DietViolation> violations;

  const DietWarning({super.key, required this.violations});

  static Map<String, List<String>> _grouped(S s, List<DietViolation> violations) {
    final groups = <String, List<String>>{};
    for (final v in violations) {
      groups.putIfAbsent(violationLabel(s, v), () => []).add(v.ingredient);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final groups = _grouped(s, violations);
    final String summary =
        groups.entries.map((e) => s.diet_violation_line(e.key, e.value.join(', '))).join(' · ');
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _showDetails(context, groups),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.triangleExclamation, size: 12, color: StatusColors.warning),
            const SizedBox(width: 6),
            Expanded(
              child: Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: StatusColors.warning)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, Map<String, List<String>> groups) {
    final s = S.of(context);
    final theme = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.diet_title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in groups.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(s.diet_violation_line(e.key, e.value.join(', '))),
              ),
            const SizedBox(height: 4),
            Text(s.diet_detection_help, style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.ok)),
        ],
      ),
    );
  }
}
