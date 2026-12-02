import 'package:cuicuisine/database/synchronization.dart';
import 'package:flutter/foundation.dart';

import '../utilities/app_version.dart';
import 'hive_db.dart';
import 'mongodb_connector.dart';

class DatabaseMgr with ChangeNotifier {
  static final DatabaseMgr _instance = DatabaseMgr._();
  late final HiveConnector localMgr;
  late final MongoConnector remoteMgr;
  late final Synchronization synchronization;

  bool _isOnline = false;
  bool _isCompatible = true; // optimistic: stays true until server says otherwise
  double? _syncProgress;

  String? pendingDeepLinkRecipeId;
  String? pendingDeepLinkBookId;
  String? pendingDeepLinkShoppingListId;
  String? pendingDeepLinkMealPlanId;

  /// Pending access requests per owned book (refreshed at each sync).
  Map<String, int> _accessRequestCounts = {};
  Map<String, int> get accessRequestCounts => _accessRequestCounts;
  set accessRequestCounts(Map<String, int> value) {
    _accessRequestCounts = value;
    notifyListeners();
  }

  /// Latest app published on the server (null: unknown).
  AppVersion? _latestApp;
  AppVersion? get latestApp => _latestApp;
  set latestApp(AppVersion? value) {
    _latestApp = value;
    notifyListeners();
  }

  /// A newer app than this one is published on the server.
  bool get updateAvailable =>
      _latestApp != null && AppVersion.current != null && _latestApp!.isNewerThan(AppVersion.current!);

  bool get isOnline => _isOnline;
  bool get isCompatible => _isCompatible;
  double? get syncProgress => _syncProgress;

  set isOnline(bool value) {
    _isOnline = value;
    notifyListeners();
  }

  set isCompatible(bool value) {
    _isCompatible = value;
    notifyListeners();
  }

  set syncProgress(double? value) {
    _syncProgress = value;
    notifyListeners();
  }

  factory DatabaseMgr() {
    return _instance;
  }

  DatabaseMgr._();

  Future<void> initialize() async {
    localMgr = HiveConnector();
    await localMgr.initialize();

    const String defaultServer = 'https://mycuicuisine.duckdns.org';
    
    String? uri = localMgr.getServerUri();

    if (uri == null) {
      localMgr.saveServerUri(defaultServer);
    }

    remoteMgr = MongoConnector(server: uri ?? defaultServer);
    
    synchronization = Synchronization();
  }
}