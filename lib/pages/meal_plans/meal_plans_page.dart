import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/meal_plan_model.dart';
import 'meal_plan_page.dart';
import 'meal_plan_share_page.dart';

/// Name + period of a menu. Returns null when cancelled.
Future<(String, DateTimeRange)?> showMealPlanEditor(
  BuildContext context, {
  String? initialName,
  DateTimeRange? initialRange,
}) async {
  final s = S.of(context);
  final String locale = LocaleMgr.getLocale(context);
  final DateTime today = DateTime.now();
  DateTimeRange range = initialRange ??
      DateTimeRange(
        start: DateTime(today.year, today.month, today.day),
        end: DateTime(today.year, today.month, today.day + 6),
      );
  final controller = TextEditingController(
    text: initialName ?? s.menu_default_name(DateFormat('d MMMM', locale).format(range.start)),
  );

  return showDialog<(String, DateTimeRange)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final DateFormat format = DateFormat('EEE d MMM', locale);
        return AlertDialog(
          title: Text(initialName == null ? s.menu_new : s.menu_edit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(labelText: s.menu_name),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.date_range),
                title: Text(s.menu_period),
                subtitle: Text('${format.format(range.start)} → ${format.format(range.end)}'),
                onTap: () async {
                  final DateTimeRange? picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(today.year - 1),
                    lastDate: DateTime(today.year + 2),
                    initialDateRange: range,
                  );
                  if (picked != null) setState(() => range = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
            ElevatedButton(
              onPressed: () {
                final String name = controller.text.trim();
                if (name.isNotEmpty) Navigator.pop(context, (name, range));
              },
              child: Text(s.shopping_save),
            ),
          ],
        );
      },
    ),
  );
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
        title: Text(s.menu_title),
        actions: [
          IconButton(
            tooltip: s.menu_join,
            icon: const Icon(Icons.group_add),
            onPressed: () => showJoinMealPlanDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(s.menu_new),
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
              leading: Icon(plan.users.length > 1 ? Icons.group : Icons.restaurant_menu),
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
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            );

            return ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                header(s.menu_my_menus),
                if (mine.isEmpty) ListTile(title: Text(s.menu_none)),
                ...mine.map(tile),
                if (shared.isNotEmpty) ...[
                  header(s.shopping_shared_with_me),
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
