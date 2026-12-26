import 'dart:async';

import '../utilities/logger.dart';
import '../utilities/toast_notifier.dart';
import '../generated/l10n.dart';
import './database_mgr.dart';
import '../models/data_model.dart';
import '../models/update_model.dart';
import '../models/sync_model.dart';
import '../models/shopping_model.dart';
import '../models/meal_plan_model.dart';
import './hive_db.dart';
import './mongodb_connector.dart';

final _log = Logger('Synchronization');

class Synchronization {
  final MongoConnector _remoteMgr = DatabaseMgr().remoteMgr;
  final HiveConnector _localMgr = DatabaseMgr().localMgr;

  Synchronization();

  // Serializes pushQueue() runs: addQueueOperation() fires a push for every
  // queued operation without awaiting it, so creating then immediately
  // updating the same object (e.g. duplicateRecipe) could otherwise start two
  // overlapping drains that race their network calls out of order (the
  // update reaching the server before the create it depends on).
  Completer<void>? _pushLock;

  Future<bool> pushQueue() async {
    while (_pushLock != null) {
      await _pushLock!.future;
    }
    final completer = Completer<void>();
    _pushLock = completer;
    try {
      return await _pushQueueLocked();
    } finally {
      _pushLock = null;
      completer.complete();
    }
  }

  Future<bool> _pushQueueLocked() async {
    Operation? ope = await _localMgr.getFirstOperation();
    _log.fine("operation queue length: ${_localMgr.getQueueLength()}");
    List<Operation> failedOperations = [];

    int successCount = 0;
    int notAuthorizedCount = 0;
    int notFoundCount = 0;
    int conflictCount = 0;

    while (ope != null) {
      OperationResult operationResult = OperationResult(
        action: OperationResultAction.requeue,
        status: UpdateStatus.error,
      );

      switch (ope.type) {
        case OperationType.create:
          operationResult = await createObject(
            ope.object,
            targetBookId: ope.targetBookId,
          );
        case OperationType.update:
          operationResult = await updateObject(ope.object);
        case OperationType.delete:
          operationResult = await deleteObject(ope.object);
      }
      _log.fine(
        "${ope.id}: ${operationResult.action} ${operationResult.status}",
      );
      if (operationResult.action == OperationResultAction.requeue) {
        failedOperations.add(ope);
      } else {
        switch (operationResult.status) {
          case UpdateStatus.success:
            successCount++;
          case UpdateStatus.notAuthorized:
            notAuthorizedCount++;
          case UpdateStatus.notFound:
            notFoundCount++;
          case UpdateStatus.conflict:
            conflictCount++;
          case UpdateStatus.error:
            // should never happen
            throw UnimplementedError();
        }
      }

      ope = await _localMgr.getFirstOperation();
    }
    if (successCount > 0) {
      ToastNotifier().showSuccess(S.current.sync_pushed(successCount));
    }
    if (notAuthorizedCount > 0) {
      ToastNotifier().showError(S.current.sync_failed_not_authorized(notAuthorizedCount));
    }
    if (notFoundCount > 0) {
      ToastNotifier().showError(S.current.sync_failed_not_found(notFoundCount));
    }
    if (conflictCount > 0) {
      ToastNotifier().showError(S.current.sync_failed_conflict(conflictCount));
      // the refused changes are dropped: realign this device on the server now
      // instead of showing its outdated version until the next full sync
      await fetchNew();
    }

    if (failedOperations.isEmpty) {
      return true;
    } else {
      for (Operation ope in failedOperations) {
        _log.warning("re-queuing failed operation: ${ope.type} ${ope.object}");
        if (ope.object is RecipeUpdate && ope.type == OperationType.update) {
          _log.fine((ope.object as RecipeUpdate).toJson().toString());
        }
        if (ope.object is BookUpdate && ope.type == OperationType.update) {
          _log.fine((ope.object as BookUpdate).toJson().toString());
        }
        if (ope.object is RecipeImage && ope.type == OperationType.create) {
          _log.fine((ope.object as RecipeImage).path);
        }
        _localMgr.addQueueOperation(
          type: ope.type,
          object: ope.object,
          pushAfter: false,
        );
      }
      ToastNotifier().showWarning(S.current.sync_requeued(failedOperations.length));

      return false;
    }
  }

  Future<bool> fetchNew() async {
    String? lastChange = DatabaseMgr().localMgr.getLastChange();
    _log.fine("last change: $lastChange");
    DatabaseMgr().syncProgress = 0.0;

    if (lastChange != null) {
      bool result = await DatabaseMgr().remoteMgr.getLatestChanges(lastChange);
      if (!result) {
        _log.fine("last change not found on server");
        // await DatabaseMgr().remoteMgr.fetchAllFromUser();
      }
    } else {
      // fetchAll only when there is no local data — avoids redundant full
      // re-fetch when the server has no change record yet (e.g. new account
      // with no writes) but local data is already present.
      if (_localMgr.getUserBooks().isEmpty) {
        await DatabaseMgr().remoteMgr.fetchAllFromUser();
      } else {
        _log.fine("skipping fetchAll — local data present, no lastChange");
      }
    }
    DatabaseMgr().syncProgress = null;
    return true;
  }

  Future<bool> sync() async {
    if (!DatabaseMgr().isCompatible) return false;

    bool isOnline = await DatabaseMgr().remoteMgr.testConnexion();
    if (!isOnline) {
      return false;
    }

    await fetchNew();

    await pushQueue();

    // after the push: the server already has our pending shopping operations
    await _remoteMgr.syncShoppingLists();
    await _remoteMgr.syncMealPlans();
    await _remoteMgr.syncCellar();

    final counts = await _remoteMgr.getAccessRequestCounts();
    if (counts != null) DatabaseMgr().accessRequestCounts = counts;

    return true;
  }

  Future<OperationResult> createObject(object, {String? targetBookId}) async {
    if (object is Book) {
      return await _remoteMgr.createBook(object);
    } else if (object is Recipe) {
      return await _remoteMgr.createRecipe(object, bookId: targetBookId);
    } else if (object is RecipeImage) {
      return await _remoteMgr.uploadImage(object);
    } else if (object is ShoppingList) {
      return await _remoteMgr.createShoppingList(object);
    } else if (object is MealPlan) {
      return await _remoteMgr.createMealPlan(object);
    }

    return OperationResult(
      action: OperationResultAction.requeue,
      status: UpdateStatus.error,
    );
  }

  Future<OperationResult> updateObject(object) async {
    if (object is UserUpdate) {
      return await _remoteMgr.updateUser(object);
    } else if (object is BookUpdate) {
      return await _remoteMgr.updateBook(object);
    } else if (object is RecipeUpdate) {
      return await _remoteMgr.updateRecipe(object);
    } else if (object is ShoppingListUpdate) {
      return await _remoteMgr.updateShoppingList(object);
    } else if (object is ShoppingItemsUpsert) {
      return await _remoteMgr.upsertShoppingItems(object);
    } else if (object is ShoppingItemsDelete) {
      return await _remoteMgr.deleteShoppingItems(object);
    } else if (object is MealPlanUpdate) {
      return await _remoteMgr.updateMealPlan(object);
    } else if (object is PlannedMealsUpsert) {
      return await _remoteMgr.upsertMeals(object);
    } else if (object is PlannedMealsDelete) {
      return await _remoteMgr.deleteMeals(object);
    }

    return OperationResult(
      action: OperationResultAction.requeue,
      status: UpdateStatus.error,
    );
  }

  Future<OperationResult> deleteObject(object) async {
    if (object is AppUser) {
    } else if (object is Book) {
      return await _remoteMgr.deleteBook(object);
    } else if (object is Recipe) {
      return await _remoteMgr.deleteRecipe(object);
    } else if (object is RecipeImage) {
      return await _remoteMgr.deleteImage(object.recipeId, object.imageId);
    } else if (object is ShoppingList) {
      return await _remoteMgr.deleteShoppingList(object);
    } else if (object is MealPlan) {
      return await _remoteMgr.deleteMealPlan(object);
    }

    return OperationResult(
      action: OperationResultAction.requeue,
      status: UpdateStatus.error,
    );
  }
}
