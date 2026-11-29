import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/meal_plan_model.dart';
import 'meal_plan_page.dart';
import 'meal_plan_share_page.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../../widgets/core_widgets/profile_avatar.dart';
import '../../widgets/core_widgets/action_sheet.dart';

/// Name + period of a menu (full page, like the other name pages).
/// Returns null when cancelled.
Future<(String, DateTimeRange)?> showMealPlanEditor(
  BuildContext context, {
  String? initialName,
  DateTimeRange? initialRange,
}) {
  return Navigator.of(context).push<(String, DateTimeRange)>(MaterialPageRoute(
    builder: (_) => MealPlanEditorPage(initialName: initialName, initialRange: initialRange),
  ));
}

class MealPlanEditorPage extends StatefulWidget {
  final String? initialName;
  final DateTimeRange? initialRange;

  const MealPlanEditorPage({super.key, this.initialName, this.initialRange});

  @override
  State<MealPlanEditorPage> createState() => _MealPlanEditorPageState();
}

class _MealPlanEditorPageState extends State<MealPlanEditorPage> {
  final TextEditingController _name = TextEditingController();
  late DateTimeRange _range;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final DateTime today = DateTime.now();
    _range = widget.initialRange ??
        DateTimeRange(
          start: DateTime(today.year, today.month, today.day),
          end: DateTime(today.year, today.month, today.day + 6),
        );
    _name.text = widget.initialName ??
        S.of(context).menu_default_name(DateFormat('d MMMM', LocaleMgr.getLocale(context)).format(_range.start));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final DateTime today = DateTime.now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
      initialDateRange: _range,
      builder: neutralPickerTheme,
    );
    if (picked != null) setState(() => _range = picked);
  }

  void _submit() {
    final String name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, (name, _range));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final DateFormat format = DateFormat('EEE d MMM', LocaleMgr.getLocale(context));

    return Scaffold(
      appBar: AppBar(title: Text(widget.initialName == null ? s.menu_new : s.menu_edit)),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MyTextField(
              label: s.menu_name,
              icon: FontAwesomeIcons.utensils,
              textEditingController: _name,
              maxLength: 60,
              autofocus: widget.initialName == null,
              textCapitalization: TextCapitalization.sentences,
              onSubmit: _submit,
            ),
            ListTile(
              leading: FaIcon(FontAwesomeIcons.calendarDays, color: theme.textTheme.bodyLarge!.color),
              title: Text(s.menu_period, style: theme.textTheme.bodyLarge),
              subtitle: Text('${format.format(_range.start)} → ${format.format(_range.end)}'),
              onTap: _pickRange,
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        label: Text(s.common_save),
        onPressed: _submit,
      ),
    );
  }
}

/// "My menus" and "Shared with me", most recent first.
class MealPlansPage extends StatefulWidget {
  const MealPlansPage({super.key});

  @override
  State<MealPlansPage> createState() => _MealPlansPageState();
}

class _MealPlansPageState extends State<MealPlansPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => DatabaseMgr().synchronization.sync());
  }

  /// "+": create a menu or join a shared one.
  Future<void> _onAdd() async {
    final s = S.of(context);
    final String? choice = await showActionSheet<String>(context, actions: [
      SheetAction('new', FontAwesomeIcons.plus, s.menu_new),
      SheetAction('join', FontAwesomeIcons.link, s.menu_join),
    ]);
    if (!mounted) return;
    if (choice == 'new') {
      await _create();
    } else if (choice == 'join') {
      await showJoinMealPlanDialog(context);
    }
  }

  Future<void> _create() async {
    final navigator = Navigator.of(context);
    final result = await showMealPlanEditor(context);
    if (result == null) return;
    final plan = await DatabaseMgr().localMgr.addMealPlan(result.$1, result.$2.start, result.$2.end);
    navigator.push(MaterialPageRoute(builder: (_) => MealPlanPage(planId: plan.id)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final String? userId = DatabaseMgr().localMgr.getUserId();
    final String locale = LocaleMgr.getLocale(context);
    final DateFormat format = DateFormat('d MMM', locale);

    return Scaffold(
      appBar: AppBar(
        leading: const ProfileAvatarButton(),
        title: Text(s.menu_title),
      ),
      floatingActionButton: FloatingActionButton(
        // unique tag: the tabs live in the same route (Hero tags must differ)
        heroTag: 'fab_meal_plans',
        tooltip: s.menu_new,
        onPressed: _onAdd,
        child: const FaIcon(FontAwesomeIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => DatabaseMgr().synchronization.sync(),
        child: ValueListenableBuilder<Box<MealPlan>>(
          valueListenable: DatabaseMgr().localMgr.mealPlansListenable(),
          builder: (context, _, _) {
            final all = DatabaseMgr().localMgr.getMealPlans()
              ..sort((a, b) => b.startDate.compareTo(a.startDate));
            final mine = all.where((p) => p.ownerId == userId).toList();
            final shared = all.where((p) => p.ownerId != userId).toList();

            Widget tile(MealPlan plan) => ListTile(
              leading: Icon(plan.users.length > 1 ? FontAwesomeIcons.userGroup : FontAwesomeIcons.calendarWeek),
              title: Text(plan.name, style: Theme.of(context).textTheme.bodyLarge),
              subtitle: Text(
                '${format.format(keyToDate(plan.startDate))} → ${format.format(keyToDate(plan.endDate))}'
                ' · ${s.menu_meals_count(plan.meals.length)}',
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MealPlanPage(planId: plan.id)),
              ),
            );

            Widget header(String title) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(title, style: Theme.of(context).textTheme.displayMedium),
            );

            return ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                header(s.menu_my_menus),
                if (mine.isEmpty) EmptyState(message: s.menu_none, icon: FontAwesomeIcons.utensils),
                ...mine.map(tile),
                if (shared.isNotEmpty) ...[
                  header(s.common_shared_with_me),
                  ...shared.map(tile),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
