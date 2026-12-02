import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';

/// A block of a page (ingredients, steps, wines...): same background, corners,
/// spacing and header everywhere. The parent sets the side margins.
///
/// Header: [icon] + [title] on the left, [actions] then an edit button (when
/// [onEdit] is set) on the right. Without title, the edit button sits at the
/// end of the content.
class SectionCard extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final List<Widget> actions;
  final VoidCallback? onEdit;
  final Widget child;

  static const double spacing = 12;

  const SectionCard({
    super.key,
    this.title,
    this.icon,
    this.actions = const [],
    this.onEdit,
    required this.child,
  });

  Widget _editButton(BuildContext context) => IconButton(
        tooltip: S.of(context).edit,
        visualDensity: VisualDensity.compact,
        icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 18),
        onPressed: onEdit,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: spacing),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12)),
      child: title == null
          ? Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [Expanded(child: child), if (onEdit != null) _editButton(context)]),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        FaIcon(icon, size: 16, color: theme.textTheme.displayMedium?.color?.withValues(alpha: .7)),
                        const SizedBox(width: 10),
                      ],
                      Expanded(child: Text(title!, style: theme.textTheme.displayMedium)),
                      ...actions,
                      if (onEdit != null) _editButton(context),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(padding: const EdgeInsets.only(right: 8), child: child),
              ],
            ),
    );
  }
}
