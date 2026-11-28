import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../widgets/core_widgets/shared_document_share_page.dart';
import 'meal_plan_page.dart';

String mealPlanShareLink(String planId) => "cuicuisine://menu/$planId";

/// Share page of a meal plan. Pops with true when the user left it.
class MealPlanSharePage extends StatelessWidget {
  final String planId;

  const MealPlanSharePage({super.key, required this.planId});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final plan = DatabaseMgr().localMgr.getMealPlan(planId);
    if (plan == null) return Scaffold(appBar: AppBar());

    return SharedDocumentSharePage(
      title: s.menu_share,
      description: s.menu_share_description,
      documentId: plan.id,
      link: mealPlanShareLink(plan.id),
      shareSubject: plan.name,
      ownerId: plan.ownerId,
      users: () => DatabaseMgr().localMgr.getMealPlan(planId)?.users ?? [],
      loadNames: () => DatabaseMgr().remoteMgr.getMealPlanUserNames(planId),
      removeUser: (userId) => DatabaseMgr().remoteMgr.removeUserFromMealPlan(planId, userId),
      leave: () => DatabaseMgr().remoteMgr.leaveMealPlan(planId),
      leaveLabel: s.menu_leave,
      leaveConfirm: s.menu_leave_confirm(plan.name),
    );
  }
}

Future<void> joinMealPlanById(BuildContext context, String id) async {
  final s = S.of(context);
  final navigator = Navigator.of(context);
  await joinSharedDocument(
    context: context,
    isMember: DatabaseMgr().localMgr.getMealPlan(id) != null,
    title: s.menu_join,
    confirm: s.menu_join_confirm,
    failed: s.menu_join_failed,
    join: () async => (await DatabaseMgr().remoteMgr.joinMealPlan(id))?.name,
    joinedMessage: s.menu_joined,
    open: () => navigator.push(MaterialPageRoute(builder: (_) => MealPlanPage(planId: id))),
  );
}

Future<void> showJoinMealPlanDialog(BuildContext context) async {
  final s = S.of(context);
  final String? id = await askSharedDocumentId(
    context,
    title: s.menu_join,
    hint: s.menu_join_hint,
    failed: s.menu_join_failed,
  );
  if (id != null && context.mounted) await joinMealPlanById(context, id);
}
