import 'package:cuicuisine/pages/recipes/recipe_name_page.dart';
import 'package:cuicuisine/themes/theme_mgr.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:diacritic/diacritic.dart';

import '../models/data_model.dart';
import '../models/recipe_filter.dart';
import '../database/database_mgr.dart';
import '../utilities/toast_notifier.dart';
import '../fonts/custom_icons.dart';
import '../generated/l10n.dart';

import 'books/book_join_page.dart';
import 'books/book_name_page.dart';
import 'books/book_settings_page.dart';
import 'recipes/recipe_page.dart';
import 'recipes/filter_page.dart';
import 'recipes/recipe_import_page.dart';
import 'shopping/shopping_list_share_page.dart';
import 'meal_plans/meal_plan_share_page.dart';
import '../widgets/shopping_widgets/shopping_add_flow.dart';

import '../widgets/book_widgets/book_new_join_dialog.dart';
import '../widgets/core_widgets/circular_button.dart';
import '../widgets/core_widgets/my_outlined_button.dart';
import '../widgets/core_widgets/search_app_bar.dart';
import '../widgets/core_widgets/alert_dialog.dart';
import '../widgets/recipe_widgets/recipe_card_tile.dart';
import '../widgets/recipe_widgets/recipe_list_tile.dart';
import '../widgets/recipe_widgets/recipe_toolbar.dart';
import '../widgets/recipe_widgets/recipe_popup_menu.dart';
import '../widgets/recipe_widgets/book_picker_popup.dart';
import '../widgets/recipe_widgets/recipe_panel_widget.dart';
import '../utilities/breakpoints.dart';
import '../utilities/logger.dart';
import '../widgets/core_widgets/empty_state.dart';
import '../widgets/core_widgets/neutral_style.dart';
import '../widgets/core_widgets/profile_avatar.dart';

final _log = Logger('HomePage');

class HomePage extends StatefulWidget {
  static const String route = '/home';

  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Book>? books;
  List<Recipe>? recipes;
  Book? selectedBook;
  AccessLevel userAccess = AccessLevel.read;

  // Recipe shown in the ultra-wide third column (≥ 1200px)
  Recipe? _panelRecipe;

  bool askForBookCreation = false;

  // filtering variables
  final RecipeFilter _filter = RecipeFilter();

  // sort and display variables
  SortMethod _sortMethod = SortMethod.nameAsc;
  final bool _isListed = true;

  // research variable
  String _research = "";
  // search scope: current book (default) or all the user's books
  bool _searchAllBooks = false;

  // popup menu position and selection
  Offset _tapPosition = const Offset(0, 0);

  // vibration access
  // bool canVibrate = false;

  @override
  void initState() {
    super.initState();
    DatabaseMgr().addListener(_onDatabaseMgrChanged);
    _filter.addListener(_onFilterChanged);
    init();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _checkPendingDeepLink(),
    );
  }

  @override
  void dispose() {
    DatabaseMgr().removeListener(_onDatabaseMgrChanged);
    _filter.removeListener(_onFilterChanged);
    _filter.dispose();
    super.dispose();
  }

  void _onDatabaseMgrChanged() {
    if (mounted) setState(() {});
  }

  void _onFilterChanged() {
    if (mounted) setState(() {});
  }

  /// Search in all the user's books, grouped by book. Only the text search
  /// applies here (tags and filters belong to one book). Opening a recipe of
  /// another book switches to that book, as a shared recipe link does.
  Widget _allBooksResults(BuildContext context) {
    final localMgr = DatabaseMgr().localMgr;
    final List<Book> userBooks = localMgr.getUserBooks()
      ..sort((a, b) => removeDiacritics(a.name.toLowerCase()).compareTo(removeDiacritics(b.name.toLowerCase())));
    final List<Widget> rows = [];
    for (final book in userBooks) {
      final matches = localMgr.getRecipesFromBook(book.id).where(_matchesSearch).toList();
      if (matches.isEmpty) continue;
      _sortMethod.sort(matches);
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text('${book.name} (${matches.length})', style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
      ));
      rows.addAll(matches.map((recipe) => RecipeListTile(
            key: ValueKey('all_${recipe.id}'),
            recipe: recipe,
            onTap: () => _openRecipeFromDeepLink(recipe.id),
          )));
    }
    if (rows.isEmpty) {
      return EmptyState(message: S.of(context).no_recipe, icon: FontAwesomeIcons.magnifyingGlass);
    }
    return ListView(padding: const EdgeInsets.only(bottom: 80), children: rows);
  }

  bool _matchesSearch(Recipe recipe) =>
      _research.isEmpty ||
      removeDiacritics(recipe.name.toLowerCase())
          .contains(removeDiacritics(_research.toLowerCase()));

  List<Recipe> _visibleRecipes([RecipeFilter? filter]) {
    final RecipeFilter f = filter ?? _filter;
    final AppUser? user = DatabaseMgr().localMgr.getUser();
    final List<Recipe> result = (recipes ?? [])
        .where((r) => f.matches(r, user) && _matchesSearch(r))
        .toList();
    _sortMethod.sort(result);
    return result;
  }

  Future<void> _openFilters() async {
    final RecipeFilter? applied = await Navigator.of(context).push<RecipeFilter>(
      MaterialPageRoute(
        builder: (_) => FilterPage(
          filter: _filter,
          bookIngredients: DatabaseMgr().localMgr
              .getBookIngredients()
              .map((bi) => bi.name)
              .toList(),
          bookTags: DatabaseMgr().localMgr.getBookTags(),
          countMatches: (draft) => _visibleRecipes(draft).length,
        ),
      ),
    );
    // null = cancelled (close button, Cancel or system back)
    if (applied == null || !mounted) return;
    _filter.assignFrom(applied);
    applied.dispose();
  }

  void init() async {
    // check if vibration available
    // if (!kIsWeb) {
    //   canVibrate = await Vibrate.canVibrate;
    // }

    // load books
    books = DatabaseMgr().localMgr.getUserBooks();

    // set default Book
    String? defaultBook = DatabaseMgr().localMgr.getCurrentBookId();

    // select book and load recipes
    if (books != null && books!.isNotEmpty) {
      if (defaultBook != null) {
        Book? foundBook = findBookFromId(defaultBook);
        if (foundBook != null) {
          // set current book
          selectedBook = foundBook;
          //get recipes and set tags and ingredients names to book
          recipes = DatabaseMgr().localMgr.getRecipesFromBook(selectedBook!.id);
          // get user access
          userAccess =
              selectedBook!.access[DatabaseMgr().localMgr.getUserId()] ??
              AccessLevel.read;
          // refresh UI
          setState(() {});
        } else {
          await setBookAsDefaultAndRefresh(books![0]);
        }
      } else {
        await setBookAsDefaultAndRefresh(books![0]);
      }
    } else {
      // books is empty or null
      if (books != null) {
        // No book available
        setState(() {
          askForBookCreation = true;
          // notify that books is empty and not null
          books = [];
        });
      }
    }
  }

  void _showCustomMenu(Recipe recipe) {
    final RenderObject? overlay = Overlay.of(
      context,
    ).context.findRenderObject();

    if (overlay != null) {
      showMenu(
        context: context,
        items: makeRecipePopupMenu(context, userAccess),
        position: RelativeRect.fromRect(
          _tapPosition & const Size(40, 40), // smaller rect, the touch area
          Offset.zero &
              overlay.semanticBounds.size, // Bigger rect, the entire screen
        ),
      )
      // This is how you handle user selection
      .then((item) async {
        // delta would be null if user taps on outside the popup menu
        // (causing it to close without making selection)
        if (item == null) return;

        if (item is String) {
          switch (item) {
            case "add_to_shopping_list":
              return showAddToShoppingListSheet(context, recipe);
            case "copy_into":
              return showBookPickerDialog(
                context: context,
                books: DatabaseMgr().localMgr.getUserBooks(
                  getWritableOnly: true,
                ),
              ).then((bookId) async {
                if (bookId != null) {
                  _log.fine("copying '${recipe.name}' to $bookId");
                  DatabaseMgr().localMgr.duplicateRecipe(recipe, bookId);
                  // update books and recipes
                  books = DatabaseMgr().localMgr.getUserBooks();
                  recipes = DatabaseMgr().localMgr.getRecipesFromBook(
                    selectedBook!.id,
                  );
                  setState(() {});
                }
              });
            case "share":
              return Share.share(
                'cuicuisine://recipe/${recipe.id}',
                subject: recipe.name,
              );
            case "remove":
              return showAlertDialog(
                action: S.of(context).remove_button,
                destructive: true,
                context: context,
                title: S.of(context).popup_delete_title,
                description: userAccess.index <= AccessLevel.read.index
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            S.of(context).popup_delete_ownership_warning,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            S
                                .of(context)
                                .popup_delete_description_as_collaborator,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            recipe.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            S.of(context).popup_delete_description_user_warning,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            S.of(context).popup_delete_description_as_owner,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            recipe.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            S.of(context).popup_delete_description_user_warning,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
              ).then((value) async {
                if (value != null && value) {
                  DatabaseMgr().localMgr.deleteRecipe(recipe.id);
                  // update book recipes
                  recipes = DatabaseMgr().localMgr.getRecipesFromBook(
                    selectedBook!.id,
                  );
                  setState(() {});
                }
              });
            default:
              throw UnimplementedError();
          }
        }
      });
    } else {
      _log.warning("overlay not found, cannot show menu");
    }
  }

  void _storePosition(TapDownDetails details) {
    _tapPosition = details.globalPosition;
  }

  Book? findBookFromId(String bookId) {
    for (Book book in books!) {
      if (book.id == bookId) {
        // set current book
        return book;
      }
    }
    return null;
  }

  Future<void> setBookAsDefaultAndRefresh(Book book) async {
    // ingredients and tags are book-specific: start fresh on another book
    if (selectedBook?.id != book.id) _filter.reset(notify: false);
    selectedBook = book;
    // store new default book
    DatabaseMgr().localMgr.saveCurrentBookId(book.id);
    DatabaseMgr().localMgr.touchBookLastOpened(book.id);
    //get recipes and set tags and ingredients names to book
    recipes = DatabaseMgr().localMgr.getRecipesFromBook(book.id);
    // get user access
    userAccess =
        DatabaseMgr().localMgr.getUserAccess(book.id) ?? AccessLevel.read;
    // refresh UI
    setState(() {});
  }

  Future<void> addNewBook() async {
    if (!DatabaseMgr().isCompatible) {
      ToastNotifier().showWarning(S.of(context).outdated_version_login_blocked);
      return;
    }
    await showAddBookDialog(context: context).then((value) {
      if (value is String && value == "new") {
        Navigator.of(context)
            .pushNamed(BookNamePage.route, arguments: {'isBookCreation': true})
            .then((value) async {
              if (value != null) {
                if (value is Book?) {
                  Book? newBook = value as Book?;
                  if (newBook != null) {
                    // load future books
                    books = DatabaseMgr().localMgr.getUserBooks();
                    // set new book as selected book
                    await setBookAsDefaultAndRefresh(newBook);
                  }
                }
              }
            });
      } else if (value is String && value == "join") {
        Navigator.of(context).pushNamed(BookJoinPage.route).then((value) async {
          if (value != null) {
            if (value is Book) {
              // load future books
              books = DatabaseMgr().localMgr.getUserBooks();
              // set new book as selected book
              await setBookAsDefaultAndRefresh(value);
            }
          }
        });
      }
    });
  }

  void _checkPendingDeepLink() {
    final recipeId = DatabaseMgr().pendingDeepLinkRecipeId;
    if (recipeId != null) {
      DatabaseMgr().pendingDeepLinkRecipeId = null;
      _openRecipeFromDeepLink(recipeId);
    }

    _checkPendingShoppingDeepLink();

    final bookId = DatabaseMgr().pendingDeepLinkBookId;
    if (bookId != null) {
      DatabaseMgr().pendingDeepLinkBookId = null;
      Navigator.of(context).pushNamed('${BookJoinPage.route}/$bookId').then((
        value,
      ) async {
        if (value is Book) {
          books = DatabaseMgr().localMgr.getUserBooks();
          await setBookAsDefaultAndRefresh(value);
        }
      });
    }
  }

  void _checkPendingShoppingDeepLink() {
    final listId = DatabaseMgr().pendingDeepLinkShoppingListId;
    if (listId != null) {
      DatabaseMgr().pendingDeepLinkShoppingListId = null;
      joinShoppingListById(context, listId);
    }
    final planId = DatabaseMgr().pendingDeepLinkMealPlanId;
    if (planId != null) {
      DatabaseMgr().pendingDeepLinkMealPlanId = null;
      joinMealPlanById(context, planId);
    }
  }

  void _openRecipeFromDeepLink(String recipeId) {
    final book = DatabaseMgr().localMgr.findBookForRecipe(recipeId);
    if (book == null) {
      ToastNotifier().showWarning(S.of(context).deeplink_recipe_not_found);
      return;
    }
    setBookAsDefaultAndRefresh(book).then((_) {
      final recipe = DatabaseMgr().localMgr.getRecipe(recipeId);
      if (recipe != null && mounted) {
        Navigator.of(context).pushNamed(
          "${RecipePage.route}/$recipeId",
          arguments: {'recipe': recipe},
        );
      }
    });
  }

  Future<void> refreshData() async {
    await DatabaseMgr().remoteMgr.testConnexion();
    _log.fine("isOnline: ${DatabaseMgr().isOnline}");
    if (DatabaseMgr().isOnline) {
      await DatabaseMgr().synchronization.sync();
    }
    // reload books
    books = DatabaseMgr().localMgr.getUserBooks();
    // set selected book
    if (selectedBook != null) {
      Book? foundBook = findBookFromId(selectedBook!.id);
      if (foundBook != null) {
        selectedBook = foundBook;
      } else {
        // current book has been deleted
        if (books!.isNotEmpty) {
          _log.fine('current book deleted, selecting first');
          selectedBook = books![0];
        } else {
          _log.info('no books remaining');
          selectedBook = null;
          return;
        }
      }
      // reload recipes
      recipes = DatabaseMgr().localMgr.getRecipesFromBook(selectedBook!.id);
      // get user access
      userAccess =
          DatabaseMgr().localMgr.getUserAccess(selectedBook!.id) ??
          AccessLevel.read;

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (askForBookCreation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        addNewBook();
      });
      askForBookCreation = false;
    }

    final bool isUltraWide = Breakpoints.isUltraWide(context);
    final bool isWide = isUltraWide || Breakpoints.isWide(context);
    final AppUser? appUser = DatabaseMgr().localMgr.getUser();

    return Scaffold(
      appBar: SearchAppBar(
        // profile (settings) on the left, as on every tab
        leading: const ProfileAvatarButton(),
        // on phones the book name opens the book list (drawer)
        titleWidget: _bookTitle(context, isWide),
        onSearchChanged: (String val) {
          setState(() {
            _research = val;
          });
        },
        extraWebButton: IconButton(
          icon: const FaIcon(FontAwesomeIcons.download),
          onPressed: () async {
            final serverUri = DatabaseMgr().localMgr.getServerUri();
            if (serverUri == null) return;
            final url = "$serverUri/apk/download";
            launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
          },
        ),
      ),
      drawer: isWide ? null : homepageDrawer(appUser),
      onDrawerChanged: isWide
          ? null
          : (isOpened) async {
              if (isOpened) {
                await DatabaseMgr().remoteMgr.testConnexion();
                setState(() {});
              }
            },
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: Theme.of(context).brightness == Brightness.dark
                ? const AssetImage("assets/images/background.png")
                : const AssetImage("assets/images/background_light.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Sidebar ──────────────────────────────────────────
                  Material(
                    color: ThemeMgr.getTheme(
                      context,
                    )!.drawerTheme.backgroundColor!,
                    child: SizedBox(
                      width: 280,
                      child: appUser != null
                          ? _sidebarContent(appUser, isWide: true)
                          : const SizedBox(),
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: ThemeMgr.getTheme(context)!.dividerColor,
                  ),
                  // ── Recipe list ───────────────────────────────────────
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: Theme.of(context).brightness == Brightness.dark
                              ? const AssetImage('assets/images/background.png')
                              : const AssetImage(
                                  'assets/images/background_light.png',
                                ),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: _buildMainContent(
                              context,
                              isWide: true,
                              isUltraWide: isUltraWide,
                            ),
                          ),
                          if (selectedBook != null &&
                              userAccess != AccessLevel.read &&
                              DatabaseMgr().isCompatible &&
                              isUltraWide)
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: FloatingActionButton(
                                heroTag: 'fab_add_recipe',
                                onPressed: _addRecipe,
                                child: const FaIcon(FontAwesomeIcons.plus),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // ── Recipe panel (≥ 1200px) — fixed 440px so the list always has room ──
                  if (isUltraWide) ...[
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: ThemeMgr.getTheme(context)!.dividerColor,
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: RecipePanelWidget(recipe: _panelRecipe),
                          ),
                          if (_panelRecipe != null &&
                              userAccess != AccessLevel.read &&
                              DatabaseMgr().isCompatible)
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: FloatingActionButton(
                                heroTag: 'fab_edit_recipe',
                                onPressed: _editPanelRecipe,
                                child: const FaIcon(FontAwesomeIcons.penToSquare),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              )
            : _buildMainContent(context, isWide: false),
      ),
      floatingActionButton:
          (isUltraWide ||
              selectedBook == null ||
              userAccess == AccessLevel.read ||
              !DatabaseMgr().isCompatible)
          ? null
          : FloatingActionButton(
              // unique tag: the tabs live in the same route (Hero tags must differ)
              heroTag: 'fab_home_add',
              onPressed: _addRecipe,
              child: const FaIcon(FontAwesomeIcons.plus),
            ),
    );
  }

  Widget _buildMainContent(
    BuildContext context, {
    required bool isWide,
    bool isUltraWide = false,
  }) {
    return Column(
      children: [
        if (!DatabaseMgr().isCompatible)
          MaterialBanner(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            backgroundColor: Theme.of(context).hintColor, // notification color
            leading: const FaIcon(
              FontAwesomeIcons.triangleExclamation,
              color: Colors.white,
            ),
            content: Text(
              S.of(context).outdated_version_banner,
              style: const TextStyle(color: Colors.white),
            ),
            actions: [
              IconButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).hintColor,
                ),
                onPressed: () async {
                  final serverUri = DatabaseMgr().localMgr.getServerUri();
                  if (serverUri == null) return;
                  final url = "$serverUri/apk/download";
                  launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                    webOnlyWindowName: '_blank',
                  );
                },
                icon: const FaIcon(FontAwesomeIcons.download, size: 14),
              ),
            ],
          ),
        if (selectedBook != null)
          RecipeToolbar(
            filter: _filter,
            sortMethod: _sortMethod,
            onSortChanged: (m) => setState(() => _sortMethod = m),
            onOpenFilters: _openFilters,
          ),
        if (selectedBook != null && _research.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
            child: Row(
              children: [
                NeutralChoiceChip(
                  label: S.of(context).search_this_book,
                  selected: !_searchAllBooks,
                  onSelected: (_) => setState(() => _searchAllBooks = false),
                ),
                const SizedBox(width: 6),
                NeutralChoiceChip(
                  label: S.of(context).search_all_books,
                  selected: _searchAllBooks,
                  onSelected: (_) => setState(() => _searchAllBooks = true),
                ),
              ],
            ),
          ),
        Expanded(
          child: selectedBook == null
              ? EmptyState(message: S.of(context).book_choice, icon: FontAwesomeIcons.book)
              : _searchAllBooks && _research.isNotEmpty
              ? _allBooksResults(context)
              : RefreshIndicator(
                  onRefresh: refreshData,
                  child: Builder(
                    builder: (context) {
                      if (recipes != null && recipes!.isNotEmpty) {
                        final List<Recipe> filteredData = _visibleRecipes();

                        // On wide screens use a 2-column grid for card mode
                        if (!_isListed && isWide) {
                          return GridView.builder(
                            padding: const EdgeInsets.all(8),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 1.4,
                                ),
                            itemCount: filteredData.length,
                            itemBuilder: (context, index) => RecipeCardTile(
                              key: ValueKey(filteredData[index].id),
                              recipe: filteredData[index],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: filteredData.length + 1,
                          itemBuilder: (context, index) {
                            if (index == filteredData.length)
                              return const SizedBox(height: 8);
                            final recipe = filteredData[index];

                            void onTap() async {
                              if (isUltraWide) {
                                setState(() {
                                  _panelRecipe = recipe;
                                });
                                return;
                              }
                              final navigator = Navigator.of(context);
                              final result = await navigator.pushNamed(
                                "${RecipePage.route}/${recipe.id}",
                                arguments: {'recipe': recipe},
                              );
                              if (!mounted) return;
                              if (result == "reloadRecipes") {
                                recipes = DatabaseMgr().localMgr
                                    .getRecipesFromBook(selectedBook!.id);
                                setState(() {});
                              } else if (result == "reloadBooks") {
                                books = DatabaseMgr().localMgr.getUserBooks();
                                setState(() {});
                              }
                            }

                            if (_isListed) {
                              return RecipeListTile(
                                key: ValueKey(recipe.id),
                                recipe: recipe,
                                onTap: onTap,
                                onLongPress: DatabaseMgr().isCompatible
                                    ? () => _showCustomMenu(recipe)
                                    : null,
                                onTapDown: _storePosition,
                              );
                            } else {
                              return RecipeCardTile(
                                key: ValueKey(recipe.id),
                                recipe: recipe,
                              );
                            }
                          },
                        );
                      } else if (recipes != null) {
                        return ListView(children: [EmptyState(message: S.of(context).no_recipe, icon: FontAwesomeIcons.utensils)]);
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                ),
        ),
      ],
    );
  }

  /// "+" button: create an empty recipe or import one from a website.
  Future<void> _addRecipe() async {
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final String? choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: theme.cardColor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: FaIcon(FontAwesomeIcons.filePen, color: textStyle.color),
              title: Text(S.of(context).add_recipe_new, style: textStyle),
              onTap: () => Navigator.pop(context, 'new'),
            ),
            ListTile(
              leading: FaIcon(FontAwesomeIcons.link, color: textStyle.color),
              title: Text(S.of(context).add_recipe_import, style: textStyle),
              onTap: () => Navigator.pop(context, 'import'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'new') await _createRecipe();
    if (choice == 'import') await _importRecipe();
  }

  Future<void> _createRecipe() async {
    final navigator = Navigator.of(context);
    final name = await navigator.push<String>(
      MaterialPageRoute(builder: (_) => RecipeNamePage(currentName: "")),
    );
    if (!mounted || name == null) return;
    final newRecipeId = await DatabaseMgr().localMgr.addNewRecipe(
      name: name,
      bookId: selectedBook!.id,
    );
    if (!mounted) return;
    await _openNewRecipe(newRecipeId, isNewRecipe: true);
  }

  Future<void> _importRecipe() async {
    final String? newRecipeId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => RecipeImportPage(bookId: selectedBook!.id)),
    );
    if (!mounted || newRecipeId == null) return;
    await _openNewRecipe(newRecipeId, isNewRecipe: false);
  }

  Future<void> _openNewRecipe(String recipeId, {required bool isNewRecipe}) async {
    await Navigator.of(context).pushNamed(
      "${RecipePage.route}/$recipeId",
      arguments: {
        'recipe': DatabaseMgr().localMgr.getRecipe(recipeId),
        'isNewRecipe': isNewRecipe,
      },
    );
    if (!mounted) return;
    books = DatabaseMgr().localMgr.getUserBooks();
    final found = findBookFromId(selectedBook!.id);
    if (found != null) selectedBook = found;
    recipes = DatabaseMgr().localMgr.getRecipesFromBook(selectedBook!.id);
    setState(() {});
  }

  Future<void> _editPanelRecipe() async {
    if (_panelRecipe == null) return;
    final navigator = Navigator.of(context);
    final result = await navigator.pushNamed(
      "${RecipePage.route}/${_panelRecipe!.id}",
      arguments: {'recipe': _panelRecipe, 'isEditMode': true},
    );
    if (!mounted) return;
    if (result == "reloadRecipes" || result == "reloadBooks") {
      final updated = DatabaseMgr().localMgr.getRecipe(_panelRecipe!.id);
      recipes = DatabaseMgr().localMgr.getRecipesFromBook(selectedBook!.id);
      setState(() {
        _panelRecipe = updated ?? _panelRecipe;
      });
    }
  }

  /// "Mon livre ▾": opens the book list. Plain title on wide screens (books are
  /// always shown in the side panel).
  Widget _bookTitle(BuildContext context, bool isWide) {
    final String title = selectedBook?.name ?? S.of(context).title;
    if (isWide) return Text(title);
    final Color? color = ThemeMgr.getTheme(context)!.appBarTheme.titleTextStyle?.color;
    return Builder(
      builder: (context) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Scaffold.of(context).openDrawer(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
              Icon(Icons.arrow_drop_down, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Drawer homepageDrawer(AppUser? appUser) {
    if (appUser == null) return const Drawer();
    return Drawer(child: _sidebarContent(appUser, isWide: false));
  }

  Widget _sidebarContent(AppUser appUser, {required bool isWide}) {
    Widget addButton = MyOutlinedButton(
      text: S.of(context).add_button,
      icon: FontAwesomeIcons.plus,
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
      onPressed: addNewBook,
    );

    return Column(
      children: <Widget>[
        Stack(
          fit: StackFit.loose,
          children: [
            // the drawer is the book list: profile and settings are in the
            // app bar avatar of every tab
            SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 20, 56, 12),
                child: Text(
                  S.of(context).drawer_my_books,
                  style: ThemeMgr.getTheme(context)!.textTheme.displayLarge,
                ),
              ),
            ),
            if (defaultTargetPlatform == TargetPlatform.linux ||
                defaultTargetPlatform == TargetPlatform.macOS ||
                defaultTargetPlatform == TargetPlatform.windows)
              Container(
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(4),
                child: IconButton(
                  onPressed: refreshData,
                  icon: const FaIcon(FontAwesomeIcons.arrowsRotate),
                ),
              ),
          ],
        ),

        if (books != null && books!.isNotEmpty)
          Expanded(
            child: Builder(
              builder: (context) {
                final lastOpened = DatabaseMgr().localMgr.getBookLastOpened();
                final sortedBooks = List<Book>.from(books!)
                  ..sort(
                    (a, b) => (lastOpened[b.id] ?? 0).compareTo(
                      lastOpened[a.id] ?? 0,
                    ),
                  );
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.vertical,
                  itemCount: sortedBooks.length + 1,
                  itemBuilder: (context, int index) {
                    return index < sortedBooks.length
                        ? ListTile(
                            key: UniqueKey(),
                            leading: FaIcon(
                              sortedBooks[index].access[DatabaseMgr().localMgr
                                          .getUserId()] ==
                                      AccessLevel.own
                                  ? FontAwesomeIcons.book
                                  : sortedBooks[index].access[DatabaseMgr()
                                            .localMgr
                                            .getUserId()] ==
                                        AccessLevel.write
                                  ? CustomIcons.book_write
                                  : CustomIcons.book_read,
                            ),
                            title: Text(sortedBooks[index].name),
                            textColor:
                                selectedBook != null &&
                                    selectedBook!.id == sortedBooks[index].id
                                ? ThemeMgr.getTheme(
                                    context,
                                  )!.colorScheme.primary
                                : ThemeMgr.getTheme(
                                    context,
                                  )!.textTheme.bodyMedium!.color,
                            iconColor:
                                selectedBook != null &&
                                    selectedBook!.id == sortedBooks[index].id
                                ? ThemeMgr.getTheme(
                                    context,
                                  )!.colorScheme.primary
                                : ThemeMgr.getTheme(
                                    context,
                                  )!.textTheme.bodyMedium!.color,
                            trailing:
                                selectedBook != null &&
                                    selectedBook!.id == sortedBooks[index].id
                                ? CircularIconButton(
                                    // pending access requests (owner)
                                    icon: Badge(
                                      isLabelVisible: (DatabaseMgr().accessRequestCounts[sortedBooks[index].id] ?? 0) > 0,
                                      label: Text('${DatabaseMgr().accessRequestCounts[sortedBooks[index].id] ?? 0}'),
                                      child: FaIcon(
                                        FontAwesomeIcons.gear,
                                        color: ThemeMgr.getTheme(
                                          context,
                                        )!.textTheme.bodyLarge!.color,
                                      ),
                                    ),
                                    color: ThemeMgr.getTheme(
                                      context,
                                    )!.cardColor,
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pushNamed(
                                            "${BookSettingsPage.route}/${sortedBooks[index].id}",
                                            arguments: {
                                              'book': sortedBooks[index],
                                            },
                                          )
                                          .then((value) async {
                                            books = DatabaseMgr().localMgr
                                                .getUserBooks();
                                            if (books != null) {
                                              selectedBook = findBookFromId(
                                                selectedBook!.id,
                                              );
                                              if (selectedBook == null) {
                                                if (books!.isNotEmpty) {
                                                  selectedBook = books![0];
                                                }
                                              }
                                              setState(() {});
                                            }
                                          });
                                    },
                                  )
                                : (DatabaseMgr().accessRequestCounts[sortedBooks[index].id] ?? 0) > 0
                                ? Badge(label: Text('${DatabaseMgr().accessRequestCounts[sortedBooks[index].id]}'))
                                : null,
                            onTap: () async {
                              setBookAsDefaultAndRefresh(sortedBooks[index]);
                              if (!isWide) Navigator.pop(context);
                            },
                          )
                        : addButton;
                  },
                );
              },
            ),
          )
        else if (books != null && books!.isEmpty) ...[
          addButton,
          const Spacer(),
        ] else ...[
          const CircularProgressIndicator(),
          const Spacer(),
        ],

      ],
    );
  }
}
