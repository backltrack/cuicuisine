import 'package:hive/hive.dart';
import 'package:objectid/objectid.dart';

import 'data_model.dart';

part 'shopping_model.g.dart';

/// Recipe a shopping item quantity comes from ("for: Quiche, Salad").
@HiveType(typeId: 16)
class ShoppingSource {
  @HiveField(0)
  String recipeId;
  @HiveField(1)
  String recipeName;
  @HiveField(2)
  double? quantity;

  ShoppingSource({required this.recipeId, required this.recipeName, this.quantity});

  Map<String, dynamic> toJson() => {
    'recipeId': recipeId,
    'recipeName': recipeName,
    'quantity': quantity,
  };

  factory ShoppingSource.fromJson(Map<String, dynamic> data) => ShoppingSource(
    recipeId: data['recipeId'] as String,
    recipeName: data['recipeName'] as String? ?? '',
    quantity: (data['quantity'] as num?)?.toDouble(),
  );

  ShoppingSource copy() => ShoppingSource(recipeId: recipeId, recipeName: recipeName, quantity: quantity);
}

/// One line of a shopping list. Self-contained (name, unit, aisle are copies):
/// it does not depend on a book or a recipe still existing.
@HiveType(typeId: 17)
class ShoppingItem {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  /// null = no quantity ("salt")
  @HiveField(2)
  double? quantity;
  /// app unit code, 'none' for countable items
  @HiveField(3)
  String unit;
  @HiveField(4)
  String aisle;
  @HiveField(5)
  bool checked;
  @HiveField(6)
  List<ShoppingSource> sources;

  ShoppingItem({
    String? id,
    required this.name,
    this.quantity,
    this.unit = 'none',
    this.aisle = '',
    this.checked = false,
    List<ShoppingSource>? sources,
  }) : id = id ?? ObjectId().hexString,
       sources = sources ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'aisle': aisle,
    'checked': checked,
    'sources': sources.map((s) => s.toJson()).toList(),
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> data) => ShoppingItem(
    id: data['id'] as String,
    name: data['name'] as String,
    quantity: (data['quantity'] as num?)?.toDouble(),
    unit: data['unit'] as String? ?? 'none',
    aisle: data['aisle'] as String? ?? '',
    checked: data['checked'] as bool? ?? false,
    sources: (data['sources'] as List? ?? []).map((s) => ShoppingSource.fromJson(s)).toList(),
  );

  ShoppingItem copy() => ShoppingItem(
    id: id,
    name: name,
    quantity: quantity,
    unit: unit,
    aisle: aisle,
    checked: checked,
    sources: sources.map((s) => s.copy()).toList(),
  );
}

/// A shopping list. Each user has one private [personal] list; other lists can be shared.
@HiveType(typeId: 18)
class ShoppingList extends HiveObject implements DatabaseObject {
  @HiveField(0)
  String id;
  /// empty for the personal list: the app displays a localized name
  @HiveField(1)
  String name;
  @HiveField(2)
  String ownerId;
  @HiveField(3)
  bool personal;
  @HiveField(4)
  List<String> users;
  @HiveField(5)
  Map<String, AccessLevel> access;
  @HiveField(6)
  List<ShoppingItem> items;
  @HiveField(7)
  DateTime? lastUpdate;

  ShoppingList({
    required this.id,
    required this.name,
    required this.ownerId,
    this.personal = false,
    List<String>? users,
    Map<String, AccessLevel>? access,
    List<ShoppingItem>? items,
    this.lastUpdate,
  }) : users = users ?? [ownerId],
       access = access ?? {ownerId: AccessLevel.own},
       items = items ?? [];

  factory ShoppingList.fromJson(Map<String, dynamic> data) => ShoppingList(
    id: data['id'] as String,
    name: data['name'] as String? ?? '',
    ownerId: data['ownerId'] as String,
    personal: data['personal'] as bool? ?? false,
    users: List<String>.from(data['users'] ?? const []),
    access: (data['access'] as Map<String, dynamic>? ?? {}).map(
      (k, v) => MapEntry(k, AccessLevel.values[(v as num).toInt()]),
    ),
    items: (data['items'] as List? ?? []).map((i) => ShoppingItem.fromJson(i)).toList(),
    lastUpdate: data['lastUpdate'] != null ? DateTime.parse(data['lastUpdate']) : null,
  );

  void copyFromList(ShoppingList other) {
    name = other.name;
    ownerId = other.ownerId;
    personal = other.personal;
    users = [...other.users];
    access = {...other.access};
    items = other.items.map((i) => i.copy()).toList();
    lastUpdate = other.lastUpdate;
  }

  bool canWrite(String? userId) =>
      userId != null && (access[userId]?.index ?? -1) >= AccessLevel.write.index;

  int get remainingCount => items.where((i) => !i.checked).length;
}

// ── Queued operations (see Synchronization) ───────────────────────────

@HiveType(typeId: 19)
class ShoppingListUpdate implements DatabaseObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;

  ShoppingListUpdate({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Adds or replaces items (item level, no whole-list conflict).
@HiveType(typeId: 20)
class ShoppingItemsUpsert implements DatabaseObject {
  @HiveField(0)
  String listId;
  @HiveField(1)
  List<ShoppingItem> items;

  ShoppingItemsUpsert({required this.listId, required this.items});

  Map<String, dynamic> toJson() => {
    'listId': listId,
    'items': items.map((i) => i.toJson()).toList(),
  };
}

@HiveType(typeId: 21)
class ShoppingItemsDelete implements DatabaseObject {
  @HiveField(0)
  String listId;
  @HiveField(1)
  List<String> itemIds;

  ShoppingItemsDelete({required this.listId, required this.itemIds});

  Map<String, dynamic> toJson() => {'listId': listId, 'itemIds': itemIds};
}
