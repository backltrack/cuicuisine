import 'dart:convert';
import '../utilities/linux_data_dir.dart';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:objectid/objectid.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

import '../models/data_model.dart';
import '../models/default_data.dart';
import '../models/update_model.dart';
import '../models/sync_model.dart';
import '../models/shopping_model.dart';
import '../models/meal_plan_model.dart';
import '../utilities/unit_change.dart';
import '../models/cellar_model.dart';
import '../utilities/logger.dart';
import './database_mgr.dart';
import 'file_storage.dart';
import 'hive_migration.dart';

final _log = Logger('HiveConnector');

class HiveConnector {
  late Box<dynamic> _settingBox;
  late Box<dynamic> _serverBox;
  late Box<AppUser> _userBox;
  late Box<Book> _bookBox;
  late Box<Recipe> _recipeBox;
  late Box<OperationQueue> _queueBox;
  late Box<Operation> _queueOperationBox;
  late Box<String> _changeBox;
  late Box<dynamic> _contextBox;
  late Box<dynamic> _webImagesBox;
  late Box<ShoppingList> _shoppingListBox;
  late Box<MealPlan> _mealPlanBox;
  late Box<Cellar> _cellarBox;
  FileStorage fileStorage = FileStorage();

  HiveConnector();

  Future<void> initialize() async {
    if (!kIsWeb) {
      if (Platform.isLinux) {
        Hive.init('${LinuxDataDir.path}/hive');
      } else {
        final appDocumentDir = await path_provider
            .getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path);
      }
    }
    Hive
      ..registerAdapter(AppUserAdapter())
      ..registerAdapter(BookAdapter())
      ..registerAdapter(CommentAdapter())
      ..registerAdapter(IngredientAdapter())
      ..registerAdapter(BookIngredientAdapter())
      ..registerAdapter(TagAdapter())
      ..registerAdapter(RecipeStepAdapter())
      ..registerAdapter(IngredientSectionAdapter())
      ..registerAdapter(RecipeAdapter())
      ..registerAdapter(UserUpdateAdapter())
      ..registerAdapter(BookUpdateAdapter())
      ..registerAdapter(RecipeUpdateAdapter())
      ..registerAdapter(OperationTypeAdapter())
      ..registerAdapter(OperationAdapter())
      ..registerAdapter(OperationQueueAdapter())
      ..registerAdapter(RecipeImageAdapter())
      ..registerAdapter(AccessLevelAdapter())
      ..registerAdapter(ShoppingSourceAdapter())
      ..registerAdapter(ShoppingItemAdapter())
      ..registerAdapter(ShoppingListAdapter())
      ..registerAdapter(ShoppingListUpdateAdapter())
      ..registerAdapter(ShoppingItemsUpsertAdapter())
      ..registerAdapter(ShoppingItemsDeleteAdapter())
      ..registerAdapter(PlannedDishAdapter())
      ..registerAdapter(PlannedMealAdapter())
      ..registerAdapter(MealPlanAdapter())
      ..registerAdapter(MealPlanUpdateAdapter())
      ..registerAdapter(PlannedMealsUpsertAdapter())
      ..registerAdapter(PlannedMealsDeleteAdapter())
      ..registerAdapter(CellarWineAdapter())
      ..registerAdapter(CellarAdapter());

    _settingBox = await Hive.openBox('settings');
    _serverBox = await Hive.openBox('server');
    _userBox = await Hive.openBox('user');
    _bookBox = await Hive.openBox('books');
    _recipeBox = await Hive.openBox('recipes');
    _queueBox = await Hive.openBox('queue');
    _queueOperationBox = await Hive.openBox('queueOperations');
    _changeBox = await Hive.openBox('changes');
    _contextBox = await Hive.openBox('context');
    _webImagesBox = await Hive.openBox('webImages');
    _shoppingListBox = await Hive.openBox('shoppingLists');
    _mealPlanBox = await Hive.openBox('mealPlans');
    _cellarBox = await Hive.openBox('cellar');

    if (_queueBox.isEmpty) {
      await _queueBox.add(OperationQueue());
    }
    await HiveMigration.run(this);
    _log.info('Hive initialized');
  }

  Future<void> clearAllUserData() async {
    await _userBox.clear();
    await _bookBox.clear();
    await _recipeBox.clear();
    await _queueBox.clear();
    await _queueOperationBox.clear();
    await _changeBox.clear();
    await _contextBox.clear();
    await _webImagesBox.clear();
    await _shoppingListBox.clear();
    await _mealPlanBox.clear();
    await _cellarBox.clear();

    if (_queueBox.isEmpty) {
      await _queueBox.add(OperationQueue());
    }
  }

  // SETTINGS
  Future<void> saveTheme(int id) async {
    await _settingBox.put('theme', id);
  }

  int? loadTheme() {
    var themeId = _settingBox.get('theme');
    if (themeId is int) {
      return themeId;
    }

    return null;
  }

  bool isOnboardingDone() {
    return _settingBox.get('onboardingDone') == true;
  }

  Future<void> saveOnboardingDone() async {
    await _settingBox.put('onboardingDone', true);
  }

  Future<void> saveLocale(String locale) async {
    await _settingBox.put('locale', locale);
  }

  String? loadLocale() {
    var locale = _settingBox.get('locale');
    if (locale is String) {
      return locale;
    }

    return null;
  }

  Future<void> saveWakelock(bool activated) async {
    await _settingBox.put('wakelock', activated);
  }

  /// Cellars left out of the wine suggestions (device setting). Stored as
  /// exclusions: a new cellar of a later import is used by default.
  Set<String> loadExcludedCellars() =>
      {...(_settingBox.get('excludedCellars') as List? ?? const []).whereType<String>()};

  Future<void> saveExcludedCellars(Set<String> cellars) async {
    await _settingBox.put('excludedCellars', cellars.toList());
  }

  /// Advanced mode of the recipe filters (OR / NOT conditions).
  bool loadAdvancedFilters() => _settingBox.get('advancedFilters') == true;

  Future<void> saveAdvancedFilters(bool advanced) async {
    await _settingBox.put('advancedFilters', advanced);
  }

  bool? loadWakelock() {
    var activated = _settingBox.get('wakelock');
    if (activated is bool) {
      return activated;
    }

    return null;
  }

  Future<void> saveCurrentBookId(String id) async {
    await _settingBox.put('currentBook', id);
  }

  Map<String, int> getBookLastOpened() {
    final raw = _settingBox.get('bookLastOpened');
    if (raw is Map) return Map<String, int>.from(raw);
    return {};
  }

  Future<void> touchBookLastOpened(String id) async {
    final map = getBookLastOpened();
    map[id] = DateTime.now().millisecondsSinceEpoch;
    await _settingBox.put('bookLastOpened', map);
  }

  String? getCurrentBookId() {
    var currentBook = _settingBox.get('currentBook');
    if (currentBook is String) {
      return currentBook;
    }

    return null;
  }

  int loadSchemaVersion() =>
      _settingBox.get('schemaVersion', defaultValue: 0) as int;
  Future<void> saveSchemaVersion(int v) => _settingBox.put('schemaVersion', v);

  Future<void> saveBookSharingAgreement(bool isValid) async {
    await _settingBox.put('bookSharing', isValid);
  }

  bool? loadBookSharingAgreement() {
    var isValid = _settingBox.get('bookSharing');
    if (isValid is bool) {
      return isValid;
    }

    return null;
  }

  // SERVER
  Future<void> saveServerUri(String uri) async {
    try {
      await _serverBox.put('uri', uri);
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  String? getServerUri() {
    try {
      return _serverBox.get('uri');
    } on Exception {
      return null;
    }
  }

  Future<void> saveCredentials(String cred) async {
    try {
      await _serverBox.put('credentials', cred);
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  String? getCredentials() {
    try {
      return _serverBox.get('credentials');
    } on Exception {
      return null;
    }
  }

  Future<void> deleteCredentials() async {
    await _serverBox.delete('credentials');
    await _userBox.clear();
  }

  // USER //
  Future<void> setUser(AppUser appUser) async {
    try {
      await _userBox.clear();
      await _userBox.add(appUser);
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  AppUser? getUser() {
    try {
      if (_userBox.length > 0) {
        var appUser = _userBox.getAt(0);
        if (appUser is AppUser) {
          return appUser;
        }
      }
    } on Exception catch (e) {
      throw Exception(e);
    }

    return null;
  }

  Future<void> updateUser({
    String? name,
    String? email,
    List<String>? favoriteRecipes,
    List<String>? aisles,
    Map<String, String>? ingredientAisles,
    bool addToQueue = true,
  }) async {
    AppUser? user = getUser();

    if (user != null) {
      if (name != null || email != null || favoriteRecipes != null || aisles != null || ingredientAisles != null) {
        UserUpdate userUpdate = UserUpdate(id: user.id);
        if (name != null) {
          userUpdate.name = name;
          user.name = name;
        }
        if (email != null) {
          userUpdate.email = email;
          user.email = email;
        }
        if (favoriteRecipes != null) {
          userUpdate.favoriteRecipes = favoriteRecipes;
          user.favoriteRecipes = favoriteRecipes;
        }
        if (aisles != null) {
          userUpdate.aisles = aisles;
          user.aisles = aisles;
        }
        if (ingredientAisles != null) {
          userUpdate.ingredientAisles = ingredientAisles;
          user.ingredientAisles = ingredientAisles;
        }

        await user.save();

        if (addToQueue) {
          addQueueOperation(type: OperationType.update, object: userUpdate);
        }
      }
    }
  }

  String getUserName() {
    AppUser? user = getUser();
    if (user != null) {
      return user.name;
    }
    return '';
  }

  String? getUserId() {
    AppUser? user = getUser();
    if (user != null) {
      return user.id;
    }
    return null;
  }

  Future<void> updateUserLastUpdate(String id, DateTime lastUpdate) async {
    AppUser? user = getUser();

    if (user != null) {
      user.lastUpdate = lastUpdate;
      await user.save();
    }
  }

  Future<void> toggleFavorite(String recipeId) async {
    AppUser? user = getUser();
    if (user != null) {
      if (user.favoriteRecipes.contains(recipeId)) {
        List<String> list = [...user.favoriteRecipes];
        list.remove(recipeId);
        await updateUser(favoriteRecipes: list);
      } else {
        await updateUser(favoriteRecipes: [...user.favoriteRecipes, recipeId]);
      }
    }
  }

  // BOOK //
  Book? findBookForRecipe(String recipeId) {
    final String? userId = getUserId();
    if (userId == null) return null;
    try {
      return _bookBox.values.firstWhere(
        (book) =>
            book.users.contains(userId) && book.recipeIds.contains(recipeId),
      );
    } catch (_) {
      return null;
    }
  }

  Book? getBook(String bookId) {
    try {
      Book? book = _bookBox.values.firstWhere((book) => book.id == bookId);
      return book;
    } catch (e) {
      return null;
    }
  }

  List<Book> getUserBooks({bool getWritableOnly = false}) {
    String? userId = getUserId();
    if (userId != null) {
      try {
        final List<Book> userBooks = [];
        for (var book in _bookBox.values) {
          if (book.users.contains(userId)) {
            if (getWritableOnly) {
              if (book.access[userId] != null &&
                  book.access[userId]!.index >= AccessLevel.write.index) {
                userBooks.add(book);
              }
            } else {
              userBooks.add(book);
            }
          }
        }

        return userBooks;
      } on Exception catch (e) {
        throw Exception(e);
      }
    } else {
      _log.info('Disconnected');
      return [];
    }
  }

  Future<String?> addNewBook(String name, String locale) async {
    AppUser? user = getUser();
    if (user == null) return null;

    final effectiveLocale = defaultTags.containsKey(locale) ? locale : 'en';
    final List<Tag> initialTags = List<Tag>.from(defaultTags[effectiveLocale]!);
    final List<BookIngredient> initialBookIngredients =
        List<BookIngredient>.from(defaultIngredients[effectiveLocale]!);

    Book book = Book(
      id: ObjectId().hexString,
      name: name,
      recipeIds: [],
      users: [user.id],
      access: {user.id: AccessLevel.own},
      tags: initialTags,
      bookIngredients: initialBookIngredients,
    );
    await addBook(book);
    return book.id;
  }

  Future<void> addBook(Book book, {bool addToQueue = true}) async {
    try {
      await _bookBox.add(book);
      await saveCurrentBookId(book.id);

      if (addToQueue) {
        addQueueOperation(type: OperationType.create, object: book);
      }
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateBook(
    String id,
    BookUpdate bookUpdate, {
    bool addToQueue = true,
  }) async {
    Book book = _bookBox.values.firstWhere((book) => book.id == id);

    book.copyFromUpdate(bookUpdate);

    await book.save();

    if (addToQueue) {
      addQueueOperation(type: OperationType.update, object: bookUpdate);
    }
  }

  AccessLevel? getUserAccess(String bookId) {
    Book? book = getBook(bookId);
    if (book != null) {
      AccessLevel? access = book.access[getUserId()];
      if (access != null) {
        return access;
      }
    }
    return null;
  }

  List<Tag> getBookTags() {
    List<Tag> tags = [];

    String? currentBookId = getCurrentBookId();
    if (currentBookId != null) {
      Book? book = getBook(currentBookId);
      if (book != null) {
        tags = book.tags;
      }
    }

    return tags;
  }

  List<BookIngredient> getBookIngredients() {
    List<BookIngredient> ingredients = [];

    String? currentBookId = getCurrentBookId();
    if (currentBookId != null) {
      Book? book = getBook(currentBookId);
      if (book != null) {
        ingredients = book.bookIngredients;
      }
    }

    return ingredients;
  }

  List<Tag> getRecipeTags(String recipeId) {
    List<Tag> tags = [];

    Recipe? recipe = getRecipe(recipeId);
    if (recipe != null) {
      Book? currentBook = DatabaseMgr().localMgr.getCurrentBookId() != null
          ? getBook(DatabaseMgr().localMgr.getCurrentBookId()!)
          : null;
      if (currentBook != null && currentBook.recipeIds.contains(recipeId)) {
        for (Tag tag in currentBook.tags) {
          if (recipe.tags.contains(tag.id)) {
            tags.add(tag);
          }
        }
      }
    }

    return tags;
  }

  Future<void> clearBooks() async {
    try {
      await _bookBox.clear();
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateBookId(String id, String newId) async {
    Book book = _bookBox.values.firstWhere((book) => book.id == id);
    book.id = newId;
    await book.save();

    String? currentBookId = getCurrentBookId();
    if (currentBookId != null && currentBookId == id) {
      await saveCurrentBookId(newId);
    }
  }

  Future<void> updateBookLastUpdate(String id, DateTime lastUpdate) async {
    Book book = _bookBox.values.firstWhere((book) => book.id == id);
    book.lastUpdate = lastUpdate;
    await book.save();
  }

  Future<void> updateBookFromDict(Map<String, dynamic> data) async {
    Book book = _bookBox.values.firstWhere((book) => book.id == data['id']);

    if (data.keys.contains('name')) {
      book.name = data['name'];
    }
    if (data.keys.contains('recipeIds')) {
      book.recipeIds = List<String>.from(data['recipeIds']);
    }
    if (data.keys.contains('users')) {
      book.users = List<String>.from(data['users']);
    }
    if (data.keys.contains('access')) {
      Map<String, AccessLevel> access = {};
      for (String userId in data['access'].keys.toList()) {
        access[userId] = AccessLevel.values[data['access'][userId]];
      }
      book.access = access;
    }
    if (data.keys.contains('lastUpdate')) {
      book.lastUpdate = DateTime.parse(data['lastUpdate']);
    }

    await book.save();
  }

  Future<bool> removeOtherUserFromBook(String userId, Book book) async {
    if (book.access[DatabaseMgr().localMgr.getUserId()] == AccessLevel.own) {
      await DatabaseMgr().localMgr.updateBook(
        book.id,
        BookUpdate(
          id: book.id,
          users: List.from(book.users)..remove(userId),
          access: Map.from(book.access)
            ..removeWhere((key, value) => key == userId),
        ),
      );
      return true;
    }

    return false;
  }

  Future<bool> updateUserAccess(
    Book book,
    String userId,
    AccessLevel value,
  ) async {
    if (book.access[DatabaseMgr().localMgr.getUserId()] == AccessLevel.own) {
      Map<String, AccessLevel> newAccess = Map.from(book.access);
      newAccess[userId] = value;

      await DatabaseMgr().localMgr.updateBook(
        book.id,
        BookUpdate(id: book.id, access: newAccess),
      );
      return true;
    }

    return false;
  }

  Future<void> deleteBook(String id, {bool addToQueue = true}) async {
    try {
      Book book = _bookBox.values.firstWhere((book) => book.id == id);
      Book bookCopy = Book.fromBookCopy(book);
      await book.delete();

      if (addToQueue) {
        addQueueOperation(type: OperationType.delete, object: bookCopy);
      }

      for (String recipeId in bookCopy.recipeIds) {
        await deleteRecipe(recipeId, addToQueue: false);
      }
    } on StateError {
      _log.warning("book not found");
      return;
    }
  }

  Future<BookIngredient> addBookIngredient(
    String bookId,
    String name,
    String unit,
    double density,
  ) async {
    try {
      BookIngredient bookIngredient = BookIngredient(
        id: ObjectId().hexString,
        name: name,
        unit: unit,
        density: density,
      );
      await updateBook(
        bookId,
        BookUpdate(
          id: bookId,
          bookIngredients: [
            ...getBook(bookId)!.bookIngredients,
            bookIngredient,
          ],
        ),
      );
      return bookIngredient;
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  BookIngredient? getBookIngredient(String bookIngredientId) {
    if (bookIngredientId.isEmpty) return null;
    for (final book in _bookBox.values) {
      try {
        for (final bi in book.bookIngredients) {
          if (bi.id == bookIngredientId) return bi;
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  Future<bool> deleteBookIngredient(
    String bookId,
    String bookIngredientId,
  ) async {
    try {
      Book? book = getBook(bookId);
      BookIngredient? bookIngredient = getBookIngredient(bookIngredientId);
      if (book != null && bookIngredient != null) {
        if (getIngredientsRelatedToBookIngredient(bookIngredient).isNotEmpty) {
          _log.warning("ingredient in use, skipping delete");
          return false;
        }
        List<BookIngredient> updatedIngredients = List.from(
          book.bookIngredients,
        )..removeWhere((ingredient) => ingredient.id == bookIngredientId);
        await updateBook(
          bookId,
          BookUpdate(id: bookId, bookIngredients: updatedIngredients),
        );
        return true;
      }
    } on Exception catch (e) {
      throw Exception(e);
    }
    return false;
  }

  Future<void> updateBookIngredient(
    String bookId,
    String bookIngredientId, {
    String? name,
    String? unit,
    double? density,
  }) async {
    try {
      Book? book = getBook(bookId);
      BookIngredient? bookIngredient = getBookIngredient(bookIngredientId);
      if (book != null && bookIngredient != null) {
        BookIngredient updatedBookIngredient = BookIngredient(
          id: bookIngredient.id,
          name: name ?? bookIngredient.name,
          unit: unit ?? bookIngredient.unit,
          density: density ?? bookIngredient.density,
        );
        List<BookIngredient> updatedIngredients =
            List.from(book.bookIngredients)
              ..removeWhere((ingredient) => ingredient.id == bookIngredientId)
              ..add(updatedBookIngredient);
        await updateBook(
          bookId,
          BookUpdate(id: bookId, bookIngredients: updatedIngredients),
        );
      }
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  /// Recipes whose ingredients [change] modifies (quantity converted, or old
  /// unit kept as their own), with the new ingredient lists.
  List<(Recipe, List<Ingredient>)> recipesForUnitChange(String bookIngredientId, UnitChange change) {
    final result = <(Recipe, List<Ingredient>)>[];
    if (!change.changes) return result;
    for (final recipe in getAllRecipes()) {
      bool modified = false;
      final updated = recipe.recipeIngredients.map((ing) {
        final Ingredient? adapted = ing.bookIngredientId == bookIngredientId ? change.adapt(ing) : null;
        if (adapted == null) return ing;
        modified = true;
        return adapted;
      }).toList();
      if (modified) result.add((recipe, updated));
    }
    return result;
  }

  /// Applies [recipesForUnitChange] (synced as normal recipe edits).
  Future<int> applyUnitChange(String bookIngredientId, UnitChange change) async {
    final changes = recipesForUnitChange(bookIngredientId, change);
    for (final (recipe, ingredients) in changes) {
      await updateRecipe(recipe.id, RecipeUpdate(id: recipe.id, recipeIngredients: ingredients));
    }
    return changes.length;
  }

  Future<void> mergeBookIngredients(
    String bookId,
    List<String> mergeIds,
    String keepId,
  ) async {
    final idsToReplace = mergeIds.where((id) => id != keepId).toSet();
    for (final recipe in getAllRecipes()) {
      bool modified = false;
      final updatedIngredients = recipe.recipeIngredients.map((ing) {
        if (idsToReplace.contains(ing.bookIngredientId)) {
          modified = true;
          return Ingredient(
            bookIngredientId: keepId,
            quantity: ing.quantity,
            unitOverride: ing.unitOverride,
            densityOverride: ing.densityOverride,
            recipeId: ing.recipeId,
          );
        }
        return ing;
      }).toList();
      if (modified) {
        await updateRecipe(
          recipe.id,
          RecipeUpdate(id: recipe.id, recipeIngredients: updatedIngredients),
        );
      }
    }
    final book = getBook(bookId);
    if (book != null) {
      final updatedBis = book.bookIngredients
          .where((bi) => !idsToReplace.contains(bi.id))
          .toList();
      await updateBook(bookId, BookUpdate(id: bookId, bookIngredients: updatedBis));
    }
  }

  List<Ingredient> getIngredientsRelatedToBookIngredient(
    BookIngredient bookIngredient,
  ) {
    List<Ingredient> ingredients = [];
    for (Recipe recipe in getAllRecipes()) {
      for (Ingredient ingredient in recipe.recipeIngredients) {
        if (ingredient.bookIngredientId == bookIngredient.id) {
          ingredients.add(ingredient);
        }
      }
    }
    return ingredients;
  }

  int countRecipesUsingTag(String tagId) {
    return getAllRecipes().where((r) => r.tags.contains(tagId)).length;
  }

  Future<void> deleteBookTag(String bookId, String tagId) async {
    Book? book = getBook(bookId);
    if (book == null) return;
    final updatedTags = List<Tag>.from(book.tags)
      ..removeWhere((t) => t.id == tagId);
    await updateBook(bookId, BookUpdate(id: bookId, tags: updatedTags));
    for (final recipe in getAllRecipes()) {
      if (recipe.tags.contains(tagId)) {
        final updatedRecipeTags = List<String>.from(recipe.tags)..remove(tagId);
        await updateRecipe(
          recipe.id,
          RecipeUpdate(id: recipe.id, tags: updatedRecipeTags),
        );
      }
    }
  }

  Future<void> updateBookTag(
    String bookId,
    String tagId, {
    String? name,
    String? category,
  }) async {
    Book? book = getBook(bookId);
    if (book == null) return;
    final updatedTags = book.tags.map((t) {
      if (t.id != tagId) return t;
      return Tag(
        id: t.id,
        name: name ?? t.name,
        category: category ?? t.category,
      );
    }).toList();
    await updateBook(bookId, BookUpdate(id: bookId, tags: updatedTags));
  }

  // RECIPE //
  Recipe? getRecipe(String recipeId) {
    try {
      Recipe? recipe = _recipeBox.values.firstWhere(
        (recipe) => recipe.id == recipeId,
      );
      return recipe;
    } on StateError {
      return null;
    }
  }

  List<Recipe> getRecipesFromBook(String bookId) {
    List<Recipe> recipes = [];
    Set<String> seenIds = {};

    Book? book = getBook(bookId);
    if (book != null) {
      for (String recipeId in book.recipeIds) {
        if (!seenIds.add(recipeId)) continue;
        Recipe? recipe = getRecipe(recipeId);
        if (recipe != null) {
          recipes.add(recipe);
        }
      }
    }

    return recipes;
  }

  List<Recipe> getAllRecipes() {
    List<Recipe> recipes = [];

    for (Recipe recipe in _recipeBox.values) {
      recipes.add(recipe);
    }

    return recipes;
  }

  Future<void> addRecipe(
    Recipe recipe, {
    bool addToQueue = true,
    String? bookId,
  }) async {
    try {
      await _recipeBox.add(recipe);

      if (addToQueue) {
        addQueueOperation(
          type: OperationType.create,
          object: recipe,
          targetBookId: bookId,
        );
      } else {
        // if not, the recipe is fetched from more recent: not dirty
        recipe.isDirty = false;
        await recipe.save();
      }
    } on Exception catch (e) {
      throw Exception(e);
    }
  }

  Future<String> addNewRecipe({
    String name = "",
    required String bookId,
  }) async {
    Recipe recipe = Recipe(
      id: ObjectId().hexString,
      name: name,
      preparationTime: 0,
      cookingTime: 0,
      waitingTime: 0,
      tags: [],
      quantity: 2,
      recipeIngredients: [],
      steps: [],
      creationDate: DateTime.now().toUtc(),
    );
    await addRecipe(recipe, bookId: bookId);

    Book? book = getBook(bookId);
    if (book != null) {
      await updateBook(
        bookId,
        BookUpdate(id: bookId, recipeIds: [...book.recipeIds, recipe.id]),
      );
    }

    return recipe.id;
  }

  Future<void> updateRecipe(
    String id,
    RecipeUpdate recipeUpdate, {
    bool addToQueue = true,
  }) async {
    try {
      Recipe recipe = _recipeBox.values.firstWhere((recipe) => recipe.id == id);
      recipe.copyFromUpdate(recipeUpdate);
      recipe.isDirty = true;
      _log.fine("addRecipe: ${recipe.toJson()}");
      await recipe.save();
    } catch (e) {
      _log.warning('addRecipe error', e);
      return;
    }

    if (addToQueue) {
      addQueueOperation(type: OperationType.update, object: recipeUpdate);
    }
  }

  Future<void> updateRecipeFromDict(Map<String, dynamic> data) async {
    Recipe recipe = _recipeBox.values.firstWhere(
      (recipe) => recipe.id == data['id'],
    );
    if (data.keys.contains('name')) {
      recipe.name = data['name'];
    }
    if (data.keys.contains('pictures')) {
      recipe.pictures = List<String>.from(data['pictures']);
    }
    if (data.keys.contains('preparationTime')) {
      recipe.preparationTime = data['preparationTime'];
    }
    if (data.keys.contains('cookingTime')) {
      recipe.cookingTime = data['cookingTime'];
    }
    if (data.keys.contains('waitingTime')) {
      recipe.waitingTime = data['waitingTime'];
    }
    if (data.keys.contains('tags')) {
      recipe.tags = List<String>.from(data['tags']);
    }
    if (data.keys.contains('quantity')) {
      recipe.quantity = data['quantity'];
    }
    if (data.keys.contains('quantityType')) {
      recipe.quantityType = data['quantityType'];
    }
    if (data.keys.contains('steps')) {
      recipe.steps = List<RecipeStep>.from(data['steps']);
    }
    if (data.keys.contains('comments')) {
      recipe.comments = List<Comment>.from(data['comments']);
    }
    if (data.keys.contains('lastUpdate')) {
      recipe.lastUpdate = DateTime.parse(data['lastUpdate']);
    }

    await recipe.save();
  }

  Future<void> updateRecipeId(String id, String newId) async {
    Recipe recipe = _recipeBox.values.firstWhere((recipe) => recipe.id == id);
    recipe.id = newId;
    recipe.isDirty = false;
    await recipe.save();
  }

  Future<void> updateRecipeLastUpdate(String id, DateTime lastUpdate) async {
    Recipe recipe = _recipeBox.values.firstWhere((recipe) => recipe.id == id);
    recipe.lastUpdate = lastUpdate;
    recipe.isDirty = false;
    await recipe.save();
  }

  // Recipe.tags holds tag ids scoped to the book that owns the recipe (each
  // book has its own independent Tag list/ids, even for same-named defaults).
  // Duplicating into another book must remap each tag to its by-name
  // equivalent there, creating it if missing — same dedup-by-name convention
  // used when a user adds a new tag from the recipe tag editor.
  Future<List<String>> _remapTagsToBook(
    List<String> tagIds,
    String sourceBookId,
    String destinationBookId,
  ) async {
    if (tagIds.isEmpty || sourceBookId == destinationBookId) return tagIds;

    Book? sourceBook = getBook(sourceBookId);
    Book? destinationBook = getBook(destinationBookId);
    if (sourceBook == null || destinationBook == null) return [];

    List<Tag> destinationTags = List<Tag>.from(destinationBook.tags);
    List<String> mappedIds = [];

    for (String tagId in tagIds) {
      Tag? sourceTag;
      try {
        sourceTag = sourceBook.tags.firstWhere((tag) => tag.id == tagId);
      } catch (_) {
        continue;
      }

      Tag? matchingTag;
      try {
        matchingTag = destinationTags.firstWhere(
          (tag) => tag.name == sourceTag!.name,
        );
      } catch (_) {
        matchingTag = null;
      }

      if (matchingTag == null) {
        matchingTag = Tag.newTag(sourceTag.name, sourceTag.category);
        destinationTags.add(matchingTag);
      }
      mappedIds.add(matchingTag.id);
    }

    if (destinationTags.length != destinationBook.tags.length) {
      await updateBook(
        destinationBookId,
        BookUpdate(id: destinationBookId, tags: destinationTags),
      );
    }

    return mappedIds;
  }

  /// Copies [recipe] into [destinationBookId]. Another book: pass the
  /// [ingredients] mapped to the destination book's ingredients (see
  /// RecipeCopyPage), else the copy would depend on the source book.
  Future<void> duplicateRecipe(Recipe recipe, String destinationBookId,
      {List<Ingredient>? ingredients, List<IngredientSection>? ingredientSections}) async {
    AccessLevel? accessLevel = getUserAccess(destinationBookId);
    if (accessLevel == null || accessLevel.index == AccessLevel.read.index) {
      _log.warning("access denied for book");
      return;
    }

    Book? sourceBook = findBookForRecipe(recipe.id);
    List<String> mappedTags = sourceBook != null
        ? await _remapTagsToBook(recipe.tags, sourceBook.id, destinationBookId)
        : <String>[];

    String newRecipeId = await addNewRecipe(
      name: recipe.name,
      bookId: destinationBookId,
    );

    List<String> duplicatedImages = [];
    for (String imageId in recipe.pictures) {
      String? newImageId = await duplicateImage(
        recipe.id,
        imageId,
        newRecipeId,
      );
      if (newImageId != null) {
        duplicatedImages.add(newImageId);
      }
    }

    await updateRecipe(
      newRecipeId,
      RecipeUpdate(
        id: newRecipeId,
        name: recipe.name,
        preparationTime: recipe.preparationTime,
        waitingTime: recipe.waitingTime,
        cookingTime: recipe.cookingTime,
        pictures: duplicatedImages,
        quantity: recipe.quantity,
        quantityType: recipe.quantityType,
        recipeIngredients: ingredients ?? recipe.recipeIngredients,
        steps: recipe.steps,
        tags: mappedTags,
        comments: recipe.comments,
        noWine: recipe.noWine,
        ingredientSections: ingredientSections ?? recipe.ingredientSections,
      ),
    );
  }

  Future<void> deleteRecipe(String id, {bool addToQueue = true}) async {
    try {
      Recipe recipe = _recipeBox.values.firstWhere((recipe) => recipe.id == id);
      Recipe recipeCopy = Recipe.fromRecipeCopy(recipe);
      await recipe.delete();

      if (addToQueue) {
        addQueueOperation(type: OperationType.delete, object: recipeCopy);
      }
    } on StateError {
      _log.warning("recipe not found");
      return;
    }
  }

  Future<void> clearRecipes() async {
    await _recipeBox.clear();
  }

  Future<List<String>> saveRecipeImages(
    List<XFile> images,
    String recipeId,
  ) async {
    List<String> newPictures = [];
    for (XFile image in images) {
      final String newImageId = ObjectId().hexString;
      String? newPath = await fileStorage.writeImage(
        image: image,
        recipeId: recipeId,
        imageId: newImageId,
      );
      if (newPath != null) {
        newPictures.add(newImageId);

        addQueueOperation(
          type: OperationType.create,
          object: RecipeImage(
            path: newPath,
            recipeId: recipeId,
            imageId: newImageId,
          ),
        );
      }
    }
    return newPictures;
  }

  Future<bool> removeRecipeImage(String recipeId, String imageId) async {
    Recipe? recipe = getRecipe(recipeId);
    if (recipe != null) {
      if (recipe.pictures.contains(imageId)) {
        bool result = await fileStorage.deleteImage(
          recipeId: recipeId,
          imageId: imageId,
        );
        if (result) {
          addQueueOperation(
            type: OperationType.delete,
            object: RecipeImage(
              path: fileStorage.idToPath(recipeId: recipeId, imageId: imageId),
              recipeId: recipeId,
              imageId: imageId,
            ),
          );
        }
        return true;
      }
    }
    return false;
  }

  // Writes the file to local storage only — no queue operation, no change to
  // Recipe.pictures — so the image edition page can preview a picked image
  // (via the same recipeId/imageId lookup PictureListTile already uses)
  // without committing or syncing it until the user explicitly saves.
  Future<String?> stageRecipeImage(XFile image, String recipeId) async {
    final String imageId = ObjectId().hexString;
    String? path = await fileStorage.writeImage(
      image: image,
      recipeId: recipeId,
      imageId: imageId,
    );
    return path != null ? imageId : null;
  }

  // Deletes a staged image file that was never committed (queued/synced),
  // e.g. because the user removed it again or backed out of the edition page.
  Future<void> discardStagedImage(String recipeId, String imageId) async {
    await fileStorage.deleteImage(recipeId: recipeId, imageId: imageId);
  }

  // Queues the create operation for an already-staged (already-written) image.
  Future<void> commitStagedImage(String recipeId, String imageId) async {
    addQueueOperation(
      type: OperationType.create,
      object: RecipeImage(
        path: fileStorage.idToPath(recipeId: recipeId, imageId: imageId),
        recipeId: recipeId,
        imageId: imageId,
      ),
    );
  }

  Future<String?> duplicateImage(
    String recipeId,
    String imageId,
    String newRecipeId,
  ) async {
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    XFile file = XFile(path);

    List<String> newIds = await saveRecipeImages([file], newRecipeId);
    // await fileStorage.writeImage(image: file, recipeId: newRecipeId, imageId: newImageId);
    return newIds.isNotEmpty ? newIds[0] : null;
  }

  Future<void> putPicturesToStorage(List<XFile> images, String recipeId) async {
    Recipe? recipe = getRecipe(recipeId);
    if (recipe != null) {
      List<String> newPictures = await saveRecipeImages(images, recipeId);

      if (newPictures.isNotEmpty) {
        updateRecipe(
          recipeId,
          RecipeUpdate(
            id: recipeId,
            pictures: [...recipe.pictures] + newPictures,
          ),
        );
      }
    }
  }

  Future<void> removePictureFromStorage(String recipeId, String imageId) async {
    bool result = await removeRecipeImage(recipeId, imageId);
    if (result) {
      Recipe? recipe = getRecipe(recipeId);
      if (recipe != null) {
        _log.fine("pictures before removal: ${recipe.pictures}");
        recipe.pictures.remove(imageId);
        _log.fine("pictures after removal: ${recipe.pictures}");
        updateRecipe(
          recipeId,
          RecipeUpdate(id: recipeId, pictures: recipe.pictures),
        );
      }
    }
  }

  Future<Image> getRecipeImage(String recipeId, imageId) async {
    Image? image = await fileStorage.readImage(
      recipeId: recipeId,
      imageId: imageId,
    );
    if (image != null) {
      return image;
    }
    return Image.asset("assets/images/default_image.png");
  }

  Future<List<Image>> getRecipeImages(String recipeId) async {
    Recipe? recipe = getRecipe(recipeId);
    if (recipe != null) {
      List<Image> images = [];
      for (String id in recipe.pictures) {
        images.add(await getRecipeImage(recipeId, id));
      }

      return images;
    }
    return [];
  }

  Future<Image> getFirstRecipeImage(String recipeId) async {
    Recipe? recipe = getRecipe(recipeId);
    if (recipe != null) {
      if (recipe.pictures.isNotEmpty) {
        return await getRecipeImage(recipeId, recipe.pictures[0]);
      }
    }
    return Image.asset("assets/images/default_image.png");
  }

  Future<void> cleanExtraImages(Recipe recipe) async {
    _log.fine("cleaning extra images for ${recipe.id}");
    List<String> allRecipeImages = await fileStorage.getAllRecipeImages(
      recipe.id,
    );
    _log.fine("all recipe images: $allRecipeImages");
    for (String path in allRecipeImages) {
      Map<String, String>? ids = fileStorage.pathToId(path);
      _log.fine("IDs from path: $ids");
      if (ids != null && ids.containsKey('imageId')) {
        if (!recipe.pictures.contains(ids['imageId'])) {
          _log.fine(
            "deleting image ${ids['imageId']} from recipe ${recipe.id}",
          );
          await fileStorage.deleteImage(
            recipeId: recipe.id,
            imageId: ids['imageId']!,
          );
        }
      }
    }
  }

  // WEB IMAGES //
  Future<String?> writeWebImage({
    required XFile image,
    required String recipeId,
    required String imageId,
  }) async {
    String imageString = await image.readAsString();
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    await _webImagesBox.put(path, imageString);
    return path;
  }

  Future<Image?> readWebImage({
    required String recipeId,
    required String imageId,
  }) async {
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    if (_webImagesBox.containsKey(path)) {
      Uint8List bytes = base64.decode(_webImagesBox.get(path));
      return Image.memory(bytes);
    }
    return null;
  }

  Future<String?> writeWebImagefromBytes({
    required List<int> bytes,
    required String recipeId,
    required String imageId,
  }) async {
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    String imageString = base64.encode(bytes);

    await _webImagesBox.put(path, imageString);
    return path;
  }

  bool webImageExists({required String recipeId, required String imageId}) {
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    return _webImagesBox.containsKey(path);
  }

  Future<bool> deleteWebImage({
    required String recipeId,
    required String imageId,
  }) async {
    String path = fileStorage.idToPath(recipeId: recipeId, imageId: imageId);
    if (_webImagesBox.containsKey(path)) {
      await _webImagesBox.delete(path);
      return true;
    }
    return false;
  }

  // SHOPPING LISTS //

  ValueListenable<Box<ShoppingList>> shoppingListsListenable() => _shoppingListBox.listenable();

  List<ShoppingList> getShoppingLists() => _shoppingListBox.values.toList();

  ShoppingList? getShoppingList(String id) {
    for (final list in _shoppingListBox.values) {
      if (list.id == id) return list;
    }
    return null;
  }

  ShoppingList? getPersonalShoppingList() {
    final String? userId = getUserId();
    for (final list in _shoppingListBox.values) {
      if (list.personal && list.ownerId == userId) return list;
    }
    return null;
  }

  /// Stores a list received from the server (no queue operation).
  Future<void> saveShoppingListFromServer(ShoppingList list) async {
    final ShoppingList? local = getShoppingList(list.id);
    if (local != null) {
      local.copyFromList(list);
      await local.save();
    } else {
      await _shoppingListBox.put(list.id, list);
    }
  }

  /// Removes lists the user is not a member of anymore (deleted or left).
  Future<void> removeShoppingListsNotIn(Set<String> ids) async {
    final toRemove = _shoppingListBox.values.where((l) => !ids.contains(l.id)).toList();
    for (final list in toRemove) {
      await list.delete();
    }
  }

  /// Removes a list from this device only (left or removed from it).
  Future<void> removeShoppingListLocally(String id) async {
    await getShoppingList(id)?.delete();
  }

  /// True when queued operations on this list were not pushed yet: the server
  /// version must not overwrite them.
  bool hasPendingShoppingOperations(String listId) {
    for (final ope in _queueOperationBox.values) {
      final object = ope.object;
      if ((object is ShoppingList && object.id == listId) ||
          (object is ShoppingListUpdate && object.id == listId) ||
          (object is ShoppingItemsUpsert && object.listId == listId) ||
          (object is ShoppingItemsDelete && object.listId == listId)) {
        return true;
      }
    }
    return false;
  }

  Future<ShoppingList> addShoppingList(String name) async {
    final list = ShoppingList(
      id: ObjectId().hexString,
      name: name,
      ownerId: getUserId() ?? '',
      lastUpdate: DateTime.now().toUtc(),
    );
    await _shoppingListBox.put(list.id, list);
    addQueueOperation(type: OperationType.create, object: list);
    return list;
  }

  Future<void> renameShoppingList(String id, String name) async {
    final list = getShoppingList(id);
    if (list == null) return;
    list.name = name;
    await list.save();
    addQueueOperation(type: OperationType.update, object: ShoppingListUpdate(id: id, name: name));
  }

  Future<void> deleteShoppingList(String id) async {
    final list = getShoppingList(id);
    if (list == null || list.personal) return;
    await list.delete();
    addQueueOperation(type: OperationType.delete, object: ShoppingList(id: id, name: '', ownerId: ''));
  }

  /// Adds or replaces items (matched by id).
  Future<void> upsertShoppingItems(String listId, List<ShoppingItem> items) async {
    final list = getShoppingList(listId);
    if (list == null || items.isEmpty) return;
    for (final item in items) {
      final int index = list.items.indexWhere((i) => i.id == item.id);
      if (index >= 0) {
        list.items[index] = item.copy();
      } else {
        list.items.add(item.copy());
      }
    }
    await list.save();
    addQueueOperation(
      type: OperationType.update,
      object: ShoppingItemsUpsert(listId: listId, items: items.map((i) => i.copy()).toList()),
    );
  }

  Future<void> deleteShoppingItems(String listId, List<String> itemIds) async {
    final list = getShoppingList(listId);
    if (list == null || itemIds.isEmpty) return;
    list.items.removeWhere((i) => itemIds.contains(i.id));
    await list.save();
    addQueueOperation(
      type: OperationType.update,
      object: ShoppingItemsDelete(listId: listId, itemIds: [...itemIds]),
    );
  }

  // MEAL PLANS //

  ValueListenable<Box<MealPlan>> mealPlansListenable() => _mealPlanBox.listenable();

  List<MealPlan> getMealPlans() => _mealPlanBox.values.toList();

  MealPlan? getMealPlan(String id) {
    for (final plan in _mealPlanBox.values) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  Future<void> saveMealPlanFromServer(MealPlan plan) async {
    final MealPlan? local = getMealPlan(plan.id);
    if (local != null) {
      local.copyFromPlan(plan);
      await local.save();
    } else {
      await _mealPlanBox.put(plan.id, plan);
    }
  }

  Future<void> removeMealPlansNotIn(Set<String> ids) async {
    final toRemove = _mealPlanBox.values.where((p) => !ids.contains(p.id)).toList();
    for (final plan in toRemove) {
      await plan.delete();
    }
  }

  Future<void> removeMealPlanLocally(String id) async {
    await getMealPlan(id)?.delete();
  }

  bool hasPendingMealPlanOperations(String planId) {
    for (final ope in _queueOperationBox.values) {
      final object = ope.object;
      if ((object is MealPlan && object.id == planId) ||
          (object is MealPlanUpdate && object.id == planId) ||
          (object is PlannedMealsUpsert && object.planId == planId) ||
          (object is PlannedMealsDelete && object.planId == planId)) {
        return true;
      }
    }
    return false;
  }

  Future<MealPlan> addMealPlan(String name, DateTime start, DateTime end) async {
    final plan = MealPlan(
      id: ObjectId().hexString,
      name: name,
      ownerId: getUserId() ?? '',
      startDate: dateToKey(start),
      endDate: dateToKey(end),
      lastUpdate: DateTime.now().toUtc(),
    );
    await _mealPlanBox.put(plan.id, plan);
    addQueueOperation(type: OperationType.create, object: plan);
    return plan;
  }

  /// Name and/or period. Meals outside a new period are deleted.
  Future<void> updateMealPlan(String id, {String? name, DateTime? start, DateTime? end}) async {
    final plan = getMealPlan(id);
    if (plan == null) return;
    if (name != null) plan.name = name;
    if (start != null) plan.startDate = dateToKey(start);
    if (end != null) plan.endDate = dateToKey(end);
    final List<String> outside = plan.meals
        .where((m) => m.date.compareTo(plan.startDate) < 0 || m.date.compareTo(plan.endDate) > 0)
        .map((m) => m.id)
        .toList();
    await plan.save();
    addQueueOperation(
      type: OperationType.update,
      object: MealPlanUpdate(
        id: id,
        name: name,
        startDate: start != null ? plan.startDate : null,
        endDate: end != null ? plan.endDate : null,
      ),
    );
    if (outside.isNotEmpty) await deleteMeals(id, outside);
  }

  /// Diets and allergies of the whole menu.
  Future<void> updateMealPlanDiets(String id, List<String> diets, List<String> excludedIngredients) async {
    final plan = getMealPlan(id);
    if (plan == null) return;
    plan.diets = [...diets];
    plan.excludedIngredients = [...excludedIngredients];
    await plan.save();
    addQueueOperation(
      type: OperationType.update,
      object: MealPlanUpdate(id: id, diets: [...diets], excludedIngredients: [...excludedIngredients]),
    );
  }

  Future<void> deleteMealPlan(String id) async {
    final plan = getMealPlan(id);
    if (plan == null) return;
    await plan.delete();
    addQueueOperation(
      type: OperationType.delete,
      object: MealPlan(id: id, name: '', ownerId: '', startDate: '', endDate: ''),
    );
  }

  Future<void> upsertMeals(String planId, List<PlannedMeal> meals) async {
    final plan = getMealPlan(planId);
    if (plan == null || meals.isEmpty) return;
    for (final meal in meals) {
      final int index = plan.meals.indexWhere((m) => m.id == meal.id);
      if (index >= 0) {
        plan.meals[index] = meal.copy();
      } else {
        plan.meals.add(meal.copy());
      }
    }
    await plan.save();
    addQueueOperation(
      type: OperationType.update,
      object: PlannedMealsUpsert(planId: planId, meals: meals.map((m) => m.copy()).toList()),
    );
  }

  Future<void> deleteMeals(String planId, List<String> mealIds) async {
    final plan = getMealPlan(planId);
    if (plan == null || mealIds.isEmpty) return;
    plan.meals.removeWhere((m) => mealIds.contains(m.id));
    await plan.save();
    addQueueOperation(
      type: OperationType.update,
      object: PlannedMealsDelete(planId: planId, mealIds: [...mealIds]),
    );
  }

  // WINE CELLAR (read-only copy of the PLOC cellar) //

  ValueListenable<Box<Cellar>> cellarListenable() => _cellarBox.listenable();

  Cellar? getCellar() => _cellarBox.get('cellar');

  Future<void> saveCellar(Cellar cellar) => _cellarBox.put('cellar', cellar);

  Future<void> clearCellar() => _cellarBox.clear();

  // QUEUE //

  Future<Operation?> popOperationFromId(String id) async {
    Operation? ope;
    int index = 0;
    for (Operation item in _queueOperationBox.values) {
      if (item.id == id) {
        ope = item;
        break;
      }
      index += 1;
    }

    if (ope != null) {
      await _queueOperationBox.deleteAt(index);
      return ope;
    }

    return null;
  }

  Future<void> addQueueOperation({
    required OperationType type,
    required DatabaseObject object,
    bool pushAfter = true,
    String? targetBookId,
  }) async {
    OperationQueue queue = _queueBox.getAt(0)!;

    Operation ope = Operation(
      id: ObjectId().hexString,
      type: type,
      object: object,
      targetBookId: targetBookId,
    );
    await _queueOperationBox.add(ope);

    queue.addOperation(ope.id);

    if (DatabaseMgr().isOnline) {
      if (pushAfter) {
        await DatabaseMgr().synchronization.pushQueue();
      }
    }
  }

  Future<Operation?> getFirstOperation() async {
    OperationQueue queue = _queueBox.getAt(0)!;
    String? operationId = queue.getFirstOperationId();

    if (operationId != null) {
      _log.fine("addQueueOperation: $operationId");
      Operation? ope = await popOperationFromId(operationId);
      if (ope != null) {
        return ope;
      }
    }

    return null;
  }

  int getQueueLength() {
    OperationQueue queue = _queueBox.getAt(0)!;
    return queue.length();
  }

  int getOperationLength() {
    //debug purpose: to check if there is a desync between queue and operations
    return _queueOperationBox.length;
  }

  int getBooksNum() {
    return _bookBox.length;
  }

  // Changes
  String createChange() {
    String change = ObjectId().hexString;
    return change;
  }

  void addChange(String change) {
    _changeBox.add(change);
  }

  String? getLastChange() {
    int lastIndex = _changeBox.length - 1;
    if (lastIndex >= 0) {
      String? lastChange = _changeBox.getAt(lastIndex);
      if (lastChange != null) {
        return lastChange;
      }
    }
    return null;
  }
}
