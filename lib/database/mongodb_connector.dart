import 'dart:async';
import 'dart:io';

import 'package:cuicuisine/database/database_mgr.dart';
import 'package:cuicuisine/database/file_storage.dart';
import 'package:cuicuisine/models/sync_model.dart';
import 'package:cuicuisine/models/update_model.dart';
import 'package:cuicuisine/security/rsa.dart';
import 'package:cuicuisine/utilities/toast_notifier.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'dart:convert';
import 'package:oauth2/oauth2.dart' as oauth2;
import '../utilities/app_version.dart';

import '../utilities/logger.dart';
import 'oauth2.dart';
import '../models/data_model.dart';
import '../models/shopping_model.dart';
import '../models/meal_plan_model.dart';
import '../models/cellar_model.dart';
import '../generated/l10n.dart';
import '../utilities/recipe_import_parser.dart';

final _log = Logger('MongoConnector');

// The server's date strings carry no timezone designator, so DateTime.parse()
// tags them isUtc=false ("local") even though the value is a UTC instant.
// That's harmless until the value is serialized again: toIso8601String()
// then omits the trailing 'Z', and the server fails to parse it as
// timezone-aware. Re-tag with the same wall-clock fields (no shift, since the
// numbers already represent UTC) before resending anything read back locally.
DateTime _asUtc(DateTime dt) => dt.isUtc
    ? dt
    : DateTime.utc(dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second, dt.millisecond, dt.microsecond);

class MongoConnector {
  String server = '';
  oauth2.Client? client;
  
  MongoConnector({required this.server});

  Future<bool> setServer(String server) async {
    try {
      Response response = await http.get(Uri.parse("$server/test_connexion"),
        headers: {
          'accept': 'application/json'
        }
      );
      DatabaseMgr().isOnline = true;
      DatabaseMgr().localMgr.saveServerUri(server);
      this.server = server;
      return response.body == "true";
    } catch (_) {
      return false;
    }
  }

  // helper
  Future<dynamic> retryFuture(Function future, int delay) async {
    _log.fine("retrying in $delay ms");
    await Future.delayed(Duration(milliseconds: delay));
    return await future();
  }

  Future<Response?> _secureGetRequest(String endpoint, {int trials=3, Duration timeout = const Duration(seconds: 10)}) async {
    if (client == null) { return null; }
    _log.fine("GET $endpoint");

    Uri serverUri = Uri.parse(server);

    var headers = {
      'accept': 'application/json',
      'Authorization': client!.credentials.accessToken
    };

    try {
      Response response = await client!.get(Uri(scheme: serverUri.scheme, host: serverUri.host, port: serverUri.port, path: endpoint), 
        headers: headers).timeout(timeout);
        
      if (response.statusCode == 401) {
        if (await refreshToken() != null) {
          return await _secureGetRequest(endpoint, trials: trials - 1, timeout: timeout);
        }
      }
      return response;
    } catch (e) {
      if (trials == 0) {
        DatabaseMgr().isOnline = false;
        return null;
      }
      _log.warning("retry ($trials left)");
      return await retryFuture(() => _secureGetRequest(endpoint, trials: trials - 1, timeout: timeout), 1000);
    }
  }

  Future<Response?> _secureDeleteRequest(String endpoint, Object data, {int trials=3}) async {
    if (client == null) { return null; }
    _log.fine("DELETE $endpoint");
    
    Uri serverUri = Uri.parse(server);

    var headers = {
      'accept': 'application/json',
      'Authorization': client!.credentials.accessToken,
      'Content-type': 'application/json'
    };

    try {
      Response response = await client!.delete(Uri(scheme: serverUri.scheme, host: serverUri.host, port: serverUri.port, path: endpoint),
        headers: headers,
        body: jsonEncode(data));

      if (response.statusCode == 401) {
        if (await refreshToken() != null) {
          return await _secureDeleteRequest(endpoint, data, trials: trials - 1);
        }
      }
      return response;
    } catch (e) {
      if (trials == 0) {
        DatabaseMgr().isOnline = false;
        return null;
      }
      _log.warning("retry ($trials left)");
      return await retryFuture(() => _secureDeleteRequest(endpoint, data, trials: trials - 1), 1000);
    }
  }

  Future<Response?> _securePostJsonRequest(String endpoint, Map<String, dynamic> data, {int trials=3}) async {
    if (client == null) { return null; }
    _log.fine("POST Json $endpoint");
    
    Uri serverUri = Uri.parse(server);

    var headers = {
      'accept': 'application/json',
      'Authorization': client!.credentials.accessToken,
      'Content-type': 'application/json'
    };

    try {
      Response response = await client!.post(Uri(scheme: serverUri.scheme, host: serverUri.host, port: serverUri.port, path: endpoint),
        headers: headers,
        body: jsonEncode(data));
      
      if (response.statusCode == 401) {
        if (await refreshToken() != null) {
          return await _securePostJsonRequest(endpoint, data, trials: trials - 1);
        }
      }
      return response;
    } catch (e) {
      if (trials == 0) {
        DatabaseMgr().isOnline = false;
        return null;
      }
      _log.warning("retry ($trials left)");
      return await retryFuture(() => _securePostJsonRequest(endpoint, data, trials: trials - 1), 1000);
    }
  }

  Future<StreamedResponse?> _securePostMultipartRequest(String endpoint, File file, List<MapEntry<String, String>> form, {int trials=3}) async {
    if (client == null) { return null; }
    _log.fine("POST Multipart $endpoint");
    
    Uri serverUri = Uri.parse(server);

    var headers = {
      'accept': 'application/json',
      'Authorization': client!.credentials.accessToken,
      'Content-Type': 'multipart/form-data'
    };

    try {
      var request = MultipartRequest('POST', Uri(scheme: serverUri.scheme, host: serverUri.host, port: serverUri.port, path: endpoint));
      request.files.add(await MultipartFile.fromPath('file', file.path, filename: file.path.split('/').last));
      request.headers.addAll(headers);
      request.fields.addEntries(form);
      StreamedResponse response = await client!.send(request);

      if (response.statusCode == 401) {
        if (await refreshToken() != null) {
          return await _securePostMultipartRequest(endpoint, file, form, trials: trials - 1);
        }
      }
      return response;
    } catch (e) {
      if (trials == 0) {
        DatabaseMgr().isOnline = false;
        return null;
      }
      _log.warning("retry ($trials left)");
      return await retryFuture(() => _securePostMultipartRequest(endpoint, file, form, trials: trials - 1), 1000);
    }
  }

  Future<dynamic> _securePutRequest(String endpoint, Object data, {int trials=3}) async {
    if (client == null) { return; }
    _log.fine("PUT $endpoint");
    
    Uri serverUri = Uri.parse(server);

    var headers = {
      'accept': 'application/json',
      'Authorization': client!.credentials.accessToken
    };

    try {
      Response response = await client!.put(Uri(scheme: serverUri.scheme, host: serverUri.host, port: serverUri.port, path: endpoint),
        headers: headers,
        body: data);

      if (response.statusCode == 401) {
        if (await refreshToken() != null) {
          return await _securePutRequest(endpoint, data, trials: trials - 1);
        }
      }
      return response;
    } catch (e) {
      if (trials == 0) {
        DatabaseMgr().isOnline = false;
        return null;
      }
      _log.warning('error', e);
      _log.warning("retry ($trials left)");
      return await retryFuture(() => _securePutRequest(endpoint, data, trials: trials - 1), 1000);
    }
  }

  // Connexion
  Future<bool> testConnexion() async {
    try {
      Response response = await http.get(Uri.parse("$server/test_connexion"),
        headers: {
          'accept': 'application/json'
      });

      bool wasOnline = DatabaseMgr().isOnline;
      bool result = bool.parse(response.body);
      if (wasOnline != result) {
        DatabaseMgr().isOnline = result;
        ToastNotifier().showInfo(result ? S.current.back_online : S.current.you_are_offline);
      }
      if (result) await checkMinimumVersion();
      return result;
    } catch (e) {
      _log.warning('error', e);
      DatabaseMgr().isOnline = false;
      ToastNotifier().showError(S.current.you_are_offline);
      return false;
    }
  }

  /// Asks the server for the minimum compatible version (below: blocked) and
  /// the latest published app (above us: an update is offered).
  /// Returns false when the server could not be reached.
  Future<bool> checkMinimumVersion() async {
    try {
      final response = await http.get(
        Uri.parse("$server/version"),
        headers: {'accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return false;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final String minimum = data['minimum_app_version'] as String;
      final AppVersion? current = AppVersion.current;
      if (current != null) DatabaseMgr().isCompatible = AppVersion.semverGte(current.version, minimum);

      final int? latestBuild = (data['latest_app_build'] as num?)?.toInt();
      DatabaseMgr().latestApp =
          latestBuild == null ? null : AppVersion(data['latest_app_version'] as String? ?? '', latestBuild);
      return true;
    } catch (_) {
      // Don't change compatibility state on network error — keep last known value.
      return false;
    }
  }

  Future<AppUser?> refreshToken() async {
    _log.fine('refreshing token');
    try {
      oauth2.Client? newClient = await OAuth2Connexion.refreshToken(serverUri: server, client: client!);
      if (newClient != null) {
        client = newClient;
        DatabaseMgr().localMgr.saveCredentials(client!.credentials.toJson());
        
        AppUser user = await fetchUser();
        await DatabaseMgr().localMgr.setUser(user);
        return user;
      }
    }
    catch (e) {
      _log.warning('error', e);
    }
    return null;
  }

  Future<AppUser?> tryReconnect() async {
    try {
      String? savedCredentials = DatabaseMgr().localMgr.getCredentials();
      if (savedCredentials != null) {
        client = OAuth2Connexion.createClientFromCredentials(savedCredentials: savedCredentials);

        try {
          AppUser user = await fetchUser();
          await DatabaseMgr().localMgr.setUser(user);
          return user;
        }
        catch (e) {
          _log.warning('token expired', e);
        }
        
      }
    }
    on SocketException {
      DatabaseMgr().isOnline = false;
    } on TimeoutException {
      DatabaseMgr().isOnline = false;
    }

    return null;
  }

  Future<bool> emailExists(String email) async {
    final response = await http.post(Uri.parse("$server/email_exists"),
      headers: {
        'accept': 'application/json',
        'Content-type': 'application/json'
      },
      body: jsonEncode({'email': email})
    );

    if (response.statusCode == 200) {
      return bool.parse(response.body);
    }
    return false;
  }

  Future<AppUser?> connectWithEmail(String email, String password, {Function? onInvalidEmail, Function? onInvalidPassword, Function(AppUser)? onSuccess}) async {
    String encPwd = await RSAEncrypter.encryptData(password);
    String encEmail = await RSAEncrypter.encryptData(email);
    
    try {
      oauth2.Client? client = await OAuth2Connexion.connectFromPassword(serverUri: server, email: encEmail, password: encPwd);
      if (client != null) {
        this.client = client;

        AppUser user = await fetchUser();
        await DatabaseMgr().localMgr.setUser(user);

        if (onSuccess != null) {
          onSuccess(user);
        }

        return user;
      }
    }
    on InvalidEmailException catch (e) {
      _log.warning('error', e);
      if (onInvalidEmail != null) {
        onInvalidEmail();
      }
    }
    on InvalidPasswordException catch (e) {
      _log.warning('error', e);
      if (onInvalidPassword != null) {
        onInvalidPassword();
      }
    }
    
    return null;
  }

  /// Step 1 of the registration: sends a verification code to [email].
  /// 'sent' | 'exists' | 'too_many', null when the server cannot be reached.
  Future<String?> sendRegistrationCode(String email) async {
    try {
      final response = await http.post(Uri.parse("$server/register/send_code"),
        headers: {'accept': 'application/json', 'Content-type': 'application/json'},
        body: jsonEncode({'email': await RSAEncrypter.encryptData(email)}),
      );
      if (response.statusCode == 200) return jsonDecode(response.body)['status'] as String?;
    } catch (e) {
      _log.warning('sendRegistrationCode', e);
    }
    return null;
  }

  /// Contact of the data controller (privacy policy), null when unreachable.
  Future<String?> getPrivacyContact() async {
    try {
      final response = await http.get(Uri.parse("$server/privacy"), headers: {'accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final String email = jsonDecode(response.body)['contactEmail'] as String? ?? '';
        return email.isEmpty ? null : email;
      }
    } catch (_) {}
    return null;
  }

  /// GDPR export: zip with donnees.json and the recipe pictures. With many
  /// pictures it takes a while: long timeout, and no retry (each retry would
  /// build the whole zip again on the server).
  Future<List<int>?> exportMyData() async {
    final response = await _secureGetRequest('/users/me/export', trials: 0, timeout: const Duration(minutes: 10));
    if (response != null && response.statusCode == 200) return response.bodyBytes;
    return null;
  }

  /// Step 2: creates the account with the code received by email.
  Future<AppUser?> registerWithEmail(String email, String password, String name, String code, {Function(AppUser)? onSuccess, Function(String)? onFailure}) async {
    String encPwd = await RSAEncrypter.encryptData(password);
    String encEmail = await RSAEncrypter.encryptData(email);
    
    try {
      oauth2.Client? client = await OAuth2Connexion.createClientFromPassword(serverUri: server, email: encEmail, password: encPwd, code: code);
      if (client != null) {
        this.client = client;

        AppUser user = await fetchUser();
        await DatabaseMgr().localMgr.setUser(user);

        DatabaseMgr().localMgr.updateUser(name: name);

        if (onSuccess != null) {
          onSuccess(user);
        }
        return user;
      }
      onFailure?.call("error");
    }
    on IncorrectPasswordException catch(e) {
      _log.warning('error', e);
      onFailure?.call("Incorrect password");
    }
    on EmailAlreadyExistsException catch(e) {
      _log.warning('error', e);
      onFailure?.call("Email already exists");
    }
    on InvalidVerificationCodeException catch(e) {
      _log.warning('error', e);
      onFailure?.call("Invalid verification code");
    }
    catch (e) {
      _log.warning('error', e);
      onFailure?.call("error");
    }
    
    return null;
  }

  Future<bool> changeUserPassword(String oldPwd, String newPwd) async {
    final response = await _securePostJsonRequest("/users/me/change_password/", 
    {
      "old_pwd": await RSAEncrypter.encryptData(oldPwd),
      "new_pwd": await RSAEncrypter.encryptData(newPwd)
    });

    if (response != null && response.statusCode == 200) {
      final bool changed = jsonDecode(utf8.decode(response.bodyBytes));
      // the server refuses the tokens issued before a password change (other
      // sessions are closed): log in again here with the new password
      final String? email = DatabaseMgr().localMgr.getUser()?.email;
      if (changed && email != null) await connectWithEmail(email, newPwd);
      return changed;
    }
    return false;
  }

  // ── Shopping lists ───────────────────────────────────────────────

  /// Registers a change on a shared document ('shopping_list', 'meal_plan')
  /// so that other members fetch it.
  Future<void> _addSharedChange(String objectType, String id, OperationType type) async {
    String change = DatabaseMgr().localMgr.createChange();
    final changeResponse = await _securePostJsonRequest('/change/add', {
      'changeId': change,
      'objectType': objectType,
      'operationType': type.index,
      'objectId': id,
    });
    if (changeResponse != null && changeResponse.statusCode == 200 && bool.parse(changeResponse.body)) {
      DatabaseMgr().localMgr.addChange(change);
    }
  }

  /// Common handling of shopping list writes: the data is saved as soon as the
  /// server answers 2xx (the change registration is best effort, lists are
  /// reconciled at each sync anyway).
  Future<OperationResult> _sharedWrite(Response? response, String objectType, String id, OperationType type) async {
    if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
      try {
        await _addSharedChange(objectType, id, type);
      } catch (e) {
        _log.warning('shopping list change registration failed', e);
      }
      return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<OperationResult> createShoppingList(ShoppingList list) async {
    final response = await _securePostJsonRequest('/shopping/create', {'id': list.id, 'name': list.name});
    return _sharedWrite(response, 'shopping_list', list.id, OperationType.create);
  }

  Future<OperationResult> updateShoppingList(ShoppingListUpdate update) async {
    final response = await _securePostJsonRequest('/shopping/update', update.toJson());
    return _sharedWrite(response, 'shopping_list', update.id, OperationType.update);
  }

  Future<OperationResult> deleteShoppingList(ShoppingList list) async {
    final response = await _secureDeleteRequest('/shopping/delete', list.id);
    return _sharedWrite(response, 'shopping_list', list.id, OperationType.delete);
  }

  Future<OperationResult> upsertShoppingItems(ShoppingItemsUpsert upsert) async {
    final response = await _securePostJsonRequest('/shopping/items/upsert', upsert.toJson());
    return _sharedWrite(response, 'shopping_list', upsert.listId, OperationType.update);
  }

  Future<OperationResult> deleteShoppingItems(ShoppingItemsDelete delete) async {
    final response = await _securePostJsonRequest('/shopping/items/delete', delete.toJson());
    return _sharedWrite(response, 'shopping_list', delete.listId, OperationType.update);
  }

  Future<ShoppingList?> fetchShoppingList(String id) async {
    final response = await _secureGetRequest('/shopping/get/$id');
    if (response != null && response.statusCode == 200) {
      return ShoppingList.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    return null;
  }

  // sharing: online only (like books)

  /// Joins a shared list and stores it locally. Returns the list, null on failure.
  Future<ShoppingList?> joinShoppingList(String id) async {
    final response = await _secureGetRequest('/shopping/join/$id');
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return null;
    final ShoppingList? list = await fetchShoppingList(id);
    if (list == null) return null;
    await DatabaseMgr().localMgr.saveShoppingListFromServer(list);
    await _addSharedChange('shopping_list', id, OperationType.update);
    return list;
  }

  /// Leaves a list shared with the user and removes it locally.
  Future<bool> leaveShoppingList(String id) async {
    final response = await _secureGetRequest('/shopping/leave/$id');
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return false;
    await _addSharedChange('shopping_list', id, OperationType.update);
    await DatabaseMgr().localMgr.removeShoppingListLocally(id);
    return true;
  }

  /// Owner only: removes a member.
  Future<bool> removeUserFromShoppingList(String listId, String userId) async {
    final response = await _securePostJsonRequest('/shopping/remove_user', {'listId': listId, 'userId': userId});
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return false;
    await _addSharedChange('shopping_list', listId, OperationType.update);
    final ShoppingList? list = await fetchShoppingList(listId);
    if (list != null) await DatabaseMgr().localMgr.saveShoppingListFromServer(list);
    return true;
  }

  /// Member names by user id.
  Future<Map<String, String>> getShoppingListUserNames(String listId) async {
    final response = await _secureGetRequest('/shopping/get_users/$listId');
    if (response != null && response.statusCode == 200) {
      return Map<String, String>.from(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    return {};
  }

  /// Reconciles local lists with the server: fetches new or updated lists and
  /// removes the ones the user is not a member of anymore. Lists with operations
  /// still waiting in the queue are left untouched until they are pushed.
  Future<bool> syncShoppingLists() async {
    final response = await _secureGetRequest('/shopping/lists');
    if (response == null || response.statusCode != 200) return false;

    final List<dynamic> summaries = jsonDecode(utf8.decode(response.bodyBytes));
    final localMgr = DatabaseMgr().localMgr;
    final Set<String> serverIds = {};

    for (final summary in summaries) {
      final String id = summary['id'] as String;
      serverIds.add(id);
      if (localMgr.hasPendingShoppingOperations(id)) continue;
      final DateTime serverUpdate = DateTime.parse(summary['lastUpdate']);
      final DateTime? localUpdate = localMgr.getShoppingList(id)?.lastUpdate;
      if (localUpdate != null && !serverUpdate.isAfter(_asUtc(localUpdate))) continue;
      final ShoppingList? list = await fetchShoppingList(id);
      if (list != null) await localMgr.saveShoppingListFromServer(list);
    }

    // lists created locally and not pushed yet are not on the server: keep them
    final pendingIds = localMgr.getShoppingLists()
        .where((l) => localMgr.hasPendingShoppingOperations(l.id))
        .map((l) => l.id);
    await localMgr.removeShoppingListsNotIn({...serverIds, ...pendingIds});
    return true;
  }

  // ── Meal plans (same model as shopping lists) ────────────────────

  Future<OperationResult> createMealPlan(MealPlan plan) async {
    final response = await _securePostJsonRequest('/mealplans/create', {
      'id': plan.id,
      'name': plan.name,
      'startDate': plan.startDate,
      'endDate': plan.endDate,
    });
    return _sharedWrite(response, 'meal_plan', plan.id, OperationType.create);
  }

  Future<OperationResult> updateMealPlan(MealPlanUpdate update) async {
    final response = await _securePostJsonRequest('/mealplans/update', update.toJson());
    return _sharedWrite(response, 'meal_plan', update.id, OperationType.update);
  }

  Future<OperationResult> deleteMealPlan(MealPlan plan) async {
    final response = await _secureDeleteRequest('/mealplans/delete', plan.id);
    return _sharedWrite(response, 'meal_plan', plan.id, OperationType.delete);
  }

  Future<OperationResult> upsertMeals(PlannedMealsUpsert upsert) async {
    final response = await _securePostJsonRequest('/mealplans/meals/upsert', upsert.toJson());
    return _sharedWrite(response, 'meal_plan', upsert.planId, OperationType.update);
  }

  Future<OperationResult> deleteMeals(PlannedMealsDelete delete) async {
    final response = await _securePostJsonRequest('/mealplans/meals/delete', delete.toJson());
    return _sharedWrite(response, 'meal_plan', delete.planId, OperationType.update);
  }

  Future<MealPlan?> fetchMealPlan(String id) async {
    final response = await _secureGetRequest('/mealplans/get/$id');
    if (response != null && response.statusCode == 200) {
      return MealPlan.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    return null;
  }

  /// See syncShoppingLists().
  Future<bool> syncMealPlans() async {
    final response = await _secureGetRequest('/mealplans/list');
    if (response == null || response.statusCode != 200) return false;

    final List<dynamic> summaries = jsonDecode(utf8.decode(response.bodyBytes));
    final localMgr = DatabaseMgr().localMgr;
    final Set<String> serverIds = {};

    for (final summary in summaries) {
      final String id = summary['id'] as String;
      serverIds.add(id);
      if (localMgr.hasPendingMealPlanOperations(id)) continue;
      final DateTime serverUpdate = DateTime.parse(summary['lastUpdate']);
      final DateTime? localUpdate = localMgr.getMealPlan(id)?.lastUpdate;
      if (localUpdate != null && !serverUpdate.isAfter(_asUtc(localUpdate))) continue;
      final MealPlan? plan = await fetchMealPlan(id);
      if (plan != null) await localMgr.saveMealPlanFromServer(plan);
    }

    final pendingIds = localMgr.getMealPlans()
        .where((p) => localMgr.hasPendingMealPlanOperations(p.id))
        .map((p) => p.id);
    await localMgr.removeMealPlansNotIn({...serverIds, ...pendingIds});
    return true;
  }

  Future<MealPlan?> joinMealPlan(String id) async {
    final response = await _secureGetRequest('/mealplans/join/$id');
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return null;
    final MealPlan? plan = await fetchMealPlan(id);
    if (plan == null) return null;
    await DatabaseMgr().localMgr.saveMealPlanFromServer(plan);
    await _addSharedChange('meal_plan', id, OperationType.update);
    return plan;
  }

  Future<bool> leaveMealPlan(String id) async {
    final response = await _secureGetRequest('/mealplans/leave/$id');
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return false;
    await _addSharedChange('meal_plan', id, OperationType.update);
    await DatabaseMgr().localMgr.removeMealPlanLocally(id);
    return true;
  }

  Future<bool> removeUserFromMealPlan(String planId, String userId) async {
    final response = await _securePostJsonRequest('/mealplans/remove_user', {'planId': planId, 'userId': userId});
    if (response == null || response.statusCode != 200 || !bool.parse(response.body)) return false;
    await _addSharedChange('meal_plan', planId, OperationType.update);
    final MealPlan? plan = await fetchMealPlan(planId);
    if (plan != null) await DatabaseMgr().localMgr.saveMealPlanFromServer(plan);
    return true;
  }

  Future<Map<String, String>> getMealPlanUserNames(String planId) async {
    final response = await _secureGetRequest('/mealplans/get_users/$planId');
    if (response != null && response.statusCode == 200) {
      return Map<String, String>.from(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    return {};
  }

  // ── Book access requests (from a shared menu) ───────────────────

  /// 'sent', 'already_member', or null when it failed (offline...).
  /// Read access to the book of [recipeId], seen in the menu [mealPlanId] or
  /// linked to an ingredient of [fromRecipeId]. 'sent', 'already_member',
  /// 'not_found' (deleted recipe) or null (offline / error).
  Future<String?> requestRecipeAccess(String recipeId, {String? mealPlanId, String? fromRecipeId}) async {
    final response = await _securePostJsonRequest('/books/request_access', {
      'recipeId': recipeId,
      if (mealPlanId != null) 'mealPlanId': mealPlanId,
      if (fromRecipeId != null) 'fromRecipeId': fromRecipeId,
    });
    if (response != null && response.statusCode == 404) return 'not_found';
    if (response == null || response.statusCode != 200) return null;
    return jsonDecode(utf8.decode(response.bodyBytes))['status'] as String?;
  }

  /// Pending requests per owned book.
  Future<Map<String, int>?> getAccessRequestCounts() async {
    final response = await _secureGetRequest('/books/access_requests_count');
    if (response == null || response.statusCode != 200) return null;
    return Map<String, dynamic>.from(jsonDecode(utf8.decode(response.bodyBytes)))
        .map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  /// Owner only: [{id, requesterName, recipeName, creationDate}].
  Future<List<Map<String, dynamic>>> getBookAccessRequests(String bookId) async {
    final response = await _secureGetRequest('/books/access_requests/$bookId');
    if (response == null || response.statusCode != 200) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  /// Accept (read access) or decline a request.
  Future<bool> answerAccessRequest(String requestId, bool accept) async {
    final response = await _securePostJsonRequest('/books/access_requests/answer', {'requestId': requestId, 'accept': accept});
    return response != null && response.statusCode == 200 && bool.parse(response.body);
  }

  // ── Wine cellar (private, read-only copy of the PLOC cellar) ────

  /// Replaces the cellar on the server, then locally. Online only.
  Future<bool> importCellar(List<CellarWine> wines) async {
    final response = await _securePostJsonRequest('/cellar/import', {'wines': wines.map((w) => w.toJson()).toList()});
    if (response == null || response.statusCode != 200) return false;
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    await DatabaseMgr().localMgr.saveCellar(Cellar(
      importDate: DateTime.parse(data['importDate']),
      wines: wines.where((w) => w.stock > 0).toList(),
    ));
    return true;
  }

  Future<bool> deleteCellar() async {
    final response = await _secureDeleteRequest('/cellar', {});
    if (response == null || response.statusCode != 200) return false;
    await DatabaseMgr().localMgr.clearCellar();
    return true;
  }

  /// Fetches the cellar when it was imported from another device.
  Future<void> syncCellar() async {
    final info = await _secureGetRequest('/cellar/info');
    if (info == null || info.statusCode != 200) return;
    final String? serverDate = jsonDecode(utf8.decode(info.bodyBytes))['importDate'] as String?;
    final localMgr = DatabaseMgr().localMgr;
    if (serverDate == null) {
      if (localMgr.getCellar() != null) await localMgr.clearCellar(); // deleted elsewhere
      return;
    }
    final DateTime? localDate = localMgr.getCellar()?.importDate;
    if (localDate != null && !DateTime.parse(serverDate).isAfter(_asUtc(localDate))) return;
    final response = await _secureGetRequest('/cellar');
    if (response == null || response.statusCode != 200) return;
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    await localMgr.saveCellar(Cellar(
      importDate: DateTime.parse(data['importDate']),
      wines: (data['wines'] as List).map((w) => CellarWine.fromJson(w)).toList(),
    ));
  }

  /// Asks the server to fetch a recipe page and extract its schema.org Recipe.
  /// Error codes: 'offline', 'invalid_url', 'fetch_failed', 'no_recipe', 'server'.
  Future<(ImportedRecipe?, String?)> importRecipeFromUrl(String url) async {
    final response = await _securePostJsonRequest("/import/recipe", {'url': url});
    if (response == null) return (null, 'offline');
    if (response.statusCode == 200) {
      return (ImportedRecipe.fromJson(jsonDecode(utf8.decode(response.bodyBytes))), null);
    }
    try {
      final detail = jsonDecode(utf8.decode(response.bodyBytes))['detail'];
      if (detail is String && const {'invalid_url', 'fetch_failed', 'no_recipe'}.contains(detail)) {
        return (null, detail);
      }
    } catch (_) {}
    return (null, 'server');
  }

  Future<Result> requestPasswordRecovery(String email) async {
    // WARNING Unsecure request
    try {
      Response response = await http.post(Uri.parse("$server/users/request_password_recovery/"),
        headers: {
          'Content-type': 'application/json'
        },
        body: jsonEncode(email)
      );

      if (response.statusCode == 200) {
        return Result.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      return Result(result: false, reason: "Server error");

    } catch (e) {
      return Result(result: false, reason: "Network issue");
    }
  }

  Future<Result> passwordRecovery(String email, String newPassword, String code) async {
    // WARNING Unsecure request
    try {
      Response response = await http.post(Uri.parse("$server/users/password_recovery/"),
        headers: {
          'Content-type': 'application/json'
        },
        body: jsonEncode({
          "email": await RSAEncrypter.encryptData(email),
          "encrypted_password": await RSAEncrypter.encryptData(newPassword),
          "security_code": await RSAEncrypter.encryptData(code)
        })
      );

      if (response.statusCode == 200) {
        return Result.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      return Result(result: false, reason: "Server error");

    } catch (e) {
      return Result(result: false, reason: "Network issue");
    }
  }

  void disconnect() {
    if (client == null) { return; }
    
    client!.close();
    DatabaseMgr().localMgr.deleteCredentials();
  }

  Future<bool> deleteUser() async {
    final response = await _secureDeleteRequest("/users/me/delete", {});
    return response != null && response.statusCode == 200;
  }

  Future<int?> getNewerChangesCount(String lastChange) async {
    final response = await _secureGetRequest('/change/newer_count/$lastChange');
    _log.fine("getNewerChangesCount status: ${response?.statusCode ?? 'no response'}");
    if (response != null && response.statusCode == 200) {
      int? count = int.tryParse(utf8.decode(response.bodyBytes));
      if (count != null) {
        return count;
      }
    }
    return null;
  }

  Future<bool> getLatestChanges(String lastChange) async {
    final response = await _secureGetRequest('/change/get/$lastChange');
    _log.fine("getLatestChanges status: ${response?.statusCode ?? 'no response'}");
    if (response != null && response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      _log.fine("changes data: $data");

      if (data['success']) {
        List<dynamic> tmp = data['changes'];
        _log.fine("changes: $tmp");
        if (tmp.isEmpty) {
          _log.fine("no new changes");
          return true;
        }
        List<MongoChange> changes = [];
        for (var element in tmp) {changes.add(MongoChange.fromJson(element));}

        final int totalChanges = changes.length;
        int processedChanges = 0;

        for (MongoChange change in changes) {
          if (change.objectType == 'user') {
            AppUser user = await fetchUser();
            AppUser? currentUser = DatabaseMgr().localMgr.getUser();

            if (currentUser != null) {
              currentUser.copyFromUser(user);
              await currentUser.save();
            }
          }
          else if (change.objectType == 'book') {
            if (change.operationType == OperationType.delete) {
              await DatabaseMgr().localMgr.deleteBook(change.objectId, addToQueue: false);
            }
            else {
              Book book = await fetchBook(change.objectId);
              Book? localBook = DatabaseMgr().localMgr.getBook(book.id);

              if (localBook != null) {
                localBook.copyFromBook(book);
                await localBook.save();
              }
              else {
                await DatabaseMgr().localMgr.addBook(book, addToQueue: false);
              }
            }
          }
          else if (change.objectType == 'recipe') {
            if (change.operationType == OperationType.delete) {
              await DatabaseMgr().localMgr.deleteRecipe(change.objectId, addToQueue: false);
            }
            else {
              Recipe? recipe = await fetchRecipe(change.objectId);
              if (recipe == null) {
                _log.warning("failed to fetch recipe ${change.objectId}");
                return false;
              }
              Recipe? localRecipe = DatabaseMgr().localMgr.getRecipe(recipe.id);

              if (localRecipe != null) {
                localRecipe.copyFromRecipe(recipe);
                await localRecipe.save();
              }
              else {
                await DatabaseMgr().localMgr.addRecipe(recipe, addToQueue: false);
              }

              await removeExtraImages(recipe);
              await downloadMissingImages(recipe);
            }
          }

          // 'shopping_list' changes: nothing to do here, lists are reconciled
          // by syncShoppingLists() at the end of each sync

          // add change to local list
          DatabaseMgr().localMgr.addChange(change.changeId);
          if (totalChanges > 0) DatabaseMgr().syncProgress = ++processedChanges / totalChanges;
        }
        return true;
      }
      _log.warning("change not found");
    }
    return false;
  }

  Future<int> fetchAllFromUser() async {
    final response = await _secureGetRequest('/users/me/fetchall');

    if (response != null && response.statusCode == 200) {

      Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data.keys.contains('books') && data.keys.contains('recipes') && data.keys.contains('lastChange')) {
        await DatabaseMgr().localMgr.clearBooks();
        await DatabaseMgr().localMgr.clearRecipes();

        List<dynamic> bookIds = data['books'];
        List<dynamic> recipeIds = data['recipes'];
        final int totalItems = bookIds.length + recipeIds.length;
        int processedItems = 0;

        for (String bookId in bookIds) {
          Book? book = await fetchBook(bookId);
          await DatabaseMgr().localMgr.addBook(book, addToQueue: false);
          if (totalItems > 0) DatabaseMgr().syncProgress = ++processedItems / totalItems;
        }

        for (String recipeId in recipeIds) {
          Recipe? recipe = await fetchRecipe(recipeId);
          if (recipe != null) {
            await DatabaseMgr().localMgr.addRecipe(recipe, addToQueue: false);

            await removeExtraImages(recipe);
            await downloadMissingImages(recipe);
          }
          else {
            _log.warning("failed to fetch recipe $recipeId");
          }
          if (totalItems > 0) DatabaseMgr().syncProgress = ++processedItems / totalItems;
        }

        String? lastChange = data['lastChange'];
        _log.fine("lastChange: $lastChange");
        if (lastChange != null) {
          DatabaseMgr().localMgr.addChange(lastChange);
        }

        return bookIds.length + recipeIds.length;
      }
    }
    return 0;
  }

  // users

  Future<AppUser> fetchUser() async {

    final response = await _secureGetRequest('/users/me');

    if (response != null && response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      return AppUser.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      // If the server did not return a 200 OK response,
      // then throw an exception.
      throw Exception('Failed to load user');
    }
  }

  Future<OperationResult> updateUser(UserUpdate userUpdate) async {
    // Rebase requestDate on the locally known lastUpdate right before sending,
    // rather than trusting the timestamp frozen when the update was queued:
    // a still-pending create for the same object (or any operation ahead of
    // this one in the queue) may only resolve and bump lastUpdate after this
    // update was originally built, which would otherwise make a same-client
    // write look like a server-side conflict.
    DateTime? lastUpdate = DatabaseMgr().localMgr.getUser()?.lastUpdate;
    if (lastUpdate != null) userUpdate.requestDate = _asUtc(lastUpdate);

    final response = await _securePostJsonRequest('/users/me/update', userUpdate.toJson());

    if (response != null && response.statusCode == 200) {
      try {
        dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data == null) return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);

        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'user',
          'operationType': OperationType.update.index,
          'objectId': userUpdate.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          DatabaseMgr().localMgr.updateUserLastUpdate(userUpdate.id, DateTime.parse(data['dateTime']));
          return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }


  // Book

  Future<Book> fetchBook(String bookId) async {
    final response = await _secureGetRequest('/books/get/$bookId');

    if (response != null && response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      return Book.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      // If the server did not return a 200 OK response,
      // then throw an exception.
      throw Exception('Failed to fetch book');
    } 
  }

  Future<OperationResult> createBook(Book book) async {
    final response = await _securePutRequest('/books/create', {
      'id': book.id,
      'name': book.name,
      'tags': jsonEncode(List<Map>.generate(book.tags.length, (index) => book.tags[index].toJson())),
      'bookIngredients': jsonEncode(List<Map>.generate(book.bookIngredients.length, (index) => book.bookIngredients[index].toJson())),
    });

    if (response != null && response.statusCode == 201) {
      try {
        dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data != null) {
          DatabaseMgr().localMgr.updateBookLastUpdate(book.id, DateTime.parse(data['lastUpdate']));
        }
        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'book',
          'operationType': OperationType.create.index,
          'objectId': book.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      // Server confirmed creation (201): always delete from queue regardless of change registration
      return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<OperationResult> updateBook(BookUpdate bookUpdate) async {
    // See updateUser() above: rebase requestDate on the locally known
    // lastUpdate right before sending, not the timestamp frozen at queue time.
    DateTime? lastUpdate = DatabaseMgr().localMgr.getBook(bookUpdate.id)?.lastUpdate;
    if (lastUpdate != null) bookUpdate.requestDate = _asUtc(lastUpdate);

    final response = await _securePostJsonRequest('/books/update', bookUpdate.toJson());

    if (response != null && response.statusCode == 200) {
      try {
        dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data == null) return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);

        // Update local lastUpdate immediately after the server confirms (200) so
        // that if change registration fails and the op is requeued, the retry
        // sends the correct requestDate instead of triggering a false 409.
        DatabaseMgr().localMgr.updateBookLastUpdate(bookUpdate.id, DateTime.parse(data['dateTime']));

        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'book',
          'operationType': OperationType.update.index,
          'objectId': bookUpdate.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<bool> revokeUserFromBook(String bookId) async {
    final response = await _secureGetRequest('/books/revokeme/$bookId');

    if (response != null && response.statusCode == 200) {
      try {
        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'book',
          'operationType': OperationType.update.index,
          'objectId': bookId
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          // Remove the book and all its recipes from local storage — the user
          // no longer has access, but the book itself still exists on the
          // server for other members, so addToQueue: false.
          await DatabaseMgr().localMgr.deleteBook(bookId, addToQueue: false);
          return true;
        }
      } catch (e) {
        _log.warning('error', e);
      }
    }
    return false;
  }

  Future<String?> joinBook(String bookId) async {
    final response = await _secureGetRequest('/books/join/$bookId');

    if (response != null && response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      try {
        bool data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data) {
          await DatabaseMgr().synchronization.fetchNew();

          // fetchNew() pulls the book itself (via its change entry) but the
          // book's pre-existing recipes all predate the user's lastChange, so
          // the change-log delta never includes them. Fetch any that are still
          // missing locally after the sync.
          Book? joinedBook = DatabaseMgr().localMgr.getBook(bookId);
          if (joinedBook != null) {
            for (String recipeId in joinedBook.recipeIds) {
              if (DatabaseMgr().localMgr.getRecipe(recipeId) == null) {
                Recipe? recipe = await fetchRecipe(recipeId);
                if (recipe != null) {
                  await DatabaseMgr().localMgr.addRecipe(recipe, addToQueue: false);
                  await removeExtraImages(recipe);
                  await downloadMissingImages(recipe);
                }
              }
            }
          }
        }

        return null;
      }
      catch (e) {
        _log.warning('error', e);
        return null;
      }
    }

    return null;
  }

  Future<OperationResult> deleteBook(Book book) async {
    final response = await _secureDeleteRequest('/books/delete', book.id);

    if (response != null && response.statusCode == 200) {
      try {
        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'book',
          'operationType': OperationType.delete.index,
          'objectId': book.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<Map<String, String>> getBookUserNames(String bookId) async {
    final response = await _secureGetRequest('/books/get_users/$bookId');
    _log.fine("getBookUserNames status: ${response?.statusCode ?? 'no response'}");
    if (response != null && response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      return Map<String, String>.from(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    
    return {};
  }


  // Recipe

  Future<Recipe?> fetchRecipe(String recipeId) async {
    final response = await _secureGetRequest('/recipes/get/$recipeId');

    if (response != null && response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      try {
        return Recipe.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      catch (e) {
        _log.warning('error', e);
        return null;
      }
    } else {
      _log.warning("failed to fetch recipe, status: ${response?.statusCode}");
      return null;
    } 
  }

  Future<OperationResult> createRecipe(Recipe recipe, {String? bookId}) async {
    bookId ??= DatabaseMgr().localMgr.getCurrentBookId()!;

    final response = await _securePutRequest('/recipes/create', {
      'id': recipe.id,
      'name': recipe.name,
      'bookId': bookId
    });

    if (response != null && response.statusCode == 201) {
      try {
        dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data != null) {
          DatabaseMgr().localMgr.updateRecipeLastUpdate(recipe.id, DateTime.parse(data['lastUpdate']));
        }
        Book? book = DatabaseMgr().localMgr.getBook(bookId);
        if (book != null) {
          Book newBook = await fetchBook(bookId);
          book.copyFromBook(newBook);
          // Guard against server-side duplicates caused by retried create operations
          book.recipeIds = book.recipeIds.toSet().toList();
          await book.save();
        }

        String changeRecipe = DatabaseMgr().localMgr.createChange();
        final changeRecipeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': changeRecipe,
          'objectType': 'recipe',
          'operationType': OperationType.create.index,
          'objectId': recipe.id
        });
        String changeBook = DatabaseMgr().localMgr.createChange();
        final changeBookResponse = await _securePostJsonRequest('/change/add', {
          'changeId': changeBook,
          'objectType': 'book',
          'operationType': OperationType.update.index,
          'objectId': bookId
        });
        if (changeRecipeResponse != null && bool.parse(changeRecipeResponse.body) &&
            changeBookResponse != null && bool.parse(changeBookResponse.body)) {
          DatabaseMgr().localMgr.addChange(changeRecipe);
          DatabaseMgr().localMgr.addChange(changeBook);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      // Server confirmed creation (201): always delete from queue regardless of change registration
      return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<OperationResult> updateRecipe(RecipeUpdate recipeUpdate, {bool rebased = false}) async {
    // See updateUser() above: rebase requestDate on the locally known
    // lastUpdate right before sending, not the timestamp frozen at queue time.
    DateTime? lastUpdate = DatabaseMgr().localMgr.getRecipe(recipeUpdate.id)?.lastUpdate;
    if (lastUpdate != null) recipeUpdate.requestDate = _asUtc(lastUpdate);

    final response = await _securePostJsonRequest('/recipes/update', recipeUpdate.toJson());

    if (response != null && response.statusCode == 200) {
      try {
        dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data == null) return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);

        // Same pattern as updateBook: update local lastUpdate on 200 before
        // change registration so requeued retries don't produce false 409s.
        DatabaseMgr().localMgr.updateRecipeLastUpdate(recipeUpdate.id, DateTime.parse(data['dateTime']));

        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'recipe',
          'operationType': OperationType.update.index,
          'objectId': recipeUpdate.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
    }
    // Conflict: the recipe changed on the server (another device) since this
    // device last fetched it. Take the server version, re-apply only the fields
    // of this update on it, and send again (once): edits of different fields
    // on both devices are all kept; the same field: this edit, the latest, wins.
    if (response != null && response.statusCode == 409 && !rebased) {
      final Recipe? server = await fetchRecipe(recipeUpdate.id);
      final Recipe? local = DatabaseMgr().localMgr.getRecipe(recipeUpdate.id);
      if (server != null && local != null) {
        _log.info("conflict on recipe ${recipeUpdate.id}: rebased on the server version");
        local.copyFromRecipe(server);
        local.copyFromUpdate(recipeUpdate);
        await local.save();
        return updateRecipe(recipeUpdate, rebased: true);
      }
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<OperationResult> deleteRecipe(Recipe recipe) async {
    final response = await _secureDeleteRequest('/recipes/delete', recipe.id);

    if (response != null && response.statusCode == 200) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data != null && data['bookId'] != null && data['bookLastUpdate'] != null) {
          DatabaseMgr().localMgr.updateBookLastUpdate(
            data['bookId'] as String,
            DateTime.parse(data['bookLastUpdate'] as String),
          );
        }
        String change = DatabaseMgr().localMgr.createChange();
        final changeResponse = await _securePostJsonRequest('/change/add', {
          'changeId': change,
          'objectType': 'recipe',
          'operationType': OperationType.delete.index,
          'objectId': recipe.id
        });
        if (changeResponse != null && bool.parse(changeResponse.body)) {
          DatabaseMgr().localMgr.addChange(change);
          return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
        }
      } catch (e) {
        _log.warning('error', e);
      }
      return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<OperationResult> uploadImage(RecipeImage recipeImage) async {
    final response = await _securePostMultipartRequest('/image/upload',
      File(recipeImage.path),
      [MapEntry('recipeId', recipeImage.recipeId), MapEntry('imageId', recipeImage.imageId)]
    );

    if (response != null && response.statusCode == 200) {
      return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<MultipartFile?> downloadImage(String recipeId, String imageId) async {
    final response = await _secureGetRequest('/image/download/$recipeId/$imageId');
    if (response != null && response.statusCode == 200) {
      await DatabaseMgr().localMgr.fileStorage.writeImagefromBytes(bytes: response.bodyBytes, recipeId: recipeId, imageId: imageId);
    }
    else {
      _log.warning("unexpected status downloading image $recipeId/$imageId: ${response?.statusCode}");
    }

    return null;
  }

  Future<OperationResult> deleteImage(String recipeId, String imageId) async {
    final response = await _secureDeleteRequest('/image/delete', {
      'recipeId': recipeId,
      'imageId': imageId
    });

    if (response != null && response.statusCode == 200) {
      return OperationResult(action: OperationResultAction.delete, status: UpdateStatus.success);
    }
    if (response != null) {
      final status = UpdateStatus.getStatusFromHttpCode(response.statusCode);
      return OperationResult(action: OperationResultAction.getActionFromUpdateStatus(status), status: status);
    }
    return OperationResult(action: OperationResultAction.requeue, status: UpdateStatus.error);
  }

  Future<bool> downloadMissingImages(Recipe recipe) async {
    for (String imagePath in recipe.pictures) {
      if (!await DatabaseMgr().localMgr.fileStorage.imageExists(recipeId: recipe.id, imageId: imagePath.split('/').last)) {
        await downloadImage(recipe.id, imagePath.split('/').last);
      }
    }
    return true;
  }

  Future<bool> removeExtraImages(Recipe recipe) async {
    List<String> images = await DatabaseMgr().localMgr.fileStorage.getAllRecipeImages(recipe.id);
    
    for (String imagePath in images) {
      String imageId = DatabaseMgr().localMgr.fileStorage.pathToId(imagePath)!['imageId'] ?? "";
      if (recipe.pictures.contains(imageId)) {
        await FileStorage().deleteImage(recipeId: recipe.id, imageId: imageId);
      }
    }
    return true;
  }

  Future<String?> getLatestApk() async {
    final response = await _secureGetRequest('/apk/get_latest');
    if (response != null && response.statusCode == 200) {
      String? value = jsonDecode(utf8.decode(response.bodyBytes));
      if (value != null) {
        return value;
      }
    }
    return null;
  }
}