import '../database/database_mgr.dart';
import '../models/data_model.dart';
import '../models/update_model.dart';
import 'recipe_import_parser.dart';

/// The course of a recipe (starter, main, dessert, other) is stored as a recipe
/// tag of the "Type de plat" / "Course" tag category of its book: one per recipe,
/// the last choice wins. Users without write access keep the choice in the menu only.
class CourseTags {
  static const Map<String, Map<String, String>> _names = {
    'fr': {'category': 'Type de plat', 'starter': 'Entrée', 'main': 'Plat', 'dessert': 'Dessert'},
    'en': {'category': 'Course', 'starter': 'Starter', 'main': 'Main course', 'dessert': 'Dessert'},
  };

  static String _n(String s) => RecipeImportParser.normalizeName(s);

  static String categoryName(String locale) => (_names[locale] ?? _names['en']!)['category']!;

  static bool isCourseCategory(String category) =>
      _names.values.any((names) => _n(names['category']!) == _n(category));

  /// Course of a tag name, in any language ("Entrée", "Starter"...), else 'other'.
  static String courseOfTagName(String name) {
    for (final names in _names.values) {
      for (final course in const ['starter', 'main', 'dessert']) {
        if (_n(names[course]!) == _n(name)) return course;
      }
    }
    return 'other';
  }

  /// (course, customCourse) of a recipe from its tags, null when not tagged.
  static (String, String)? courseOfRecipe(Recipe recipe, Book? book) {
    if (book == null) return null;
    for (final tag in book.tags) {
      if (isCourseCategory(tag.category) && recipe.tags.contains(tag.id)) {
        final String course = courseOfTagName(tag.name);
        return (course, course == 'other' ? tag.name : '');
      }
    }
    return null;
  }

  static bool canTag(Book? book) {
    final String? userId = DatabaseMgr().localMgr.getUserId();
    return book != null && (book.access[userId]?.index ?? -1) >= AccessLevel.write.index;
  }

  /// Sets the course tag of the recipe (creating the tag in the book if needed).
  /// Does nothing without write access to the book.
  static Future<void> setRecipeCourse(
    Recipe recipe,
    Book? book,
    String course,
    String customCourse,
    String locale,
  ) async {
    if (!canTag(book)) return;
    final String tagName = course == 'other'
        ? customCourse.trim()
        : (_names[locale] ?? _names['en']!)[course]!;
    if (tagName.isEmpty) return;

    final courseTags = book!.tags.where((t) => isCourseCategory(t.category)).toList();
    Tag? tag;
    for (final t in courseTags) {
      final String tCourse = courseOfTagName(t.name);
      if (course == 'other' ? (tCourse == 'other' && _n(t.name) == _n(tagName)) : tCourse == course) {
        tag = t;
        break;
      }
    }
    if (tag == null) {
      // reuse the book's course category name if it already has one
      final String category = courseTags.isNotEmpty ? courseTags.first.category : categoryName(locale);
      tag = Tag.newTag(tagName, category);
      await DatabaseMgr().localMgr.updateBook(book.id, BookUpdate(id: book.id, tags: [...book.tags, tag]));
    }

    final Set<String> courseTagIds = courseTags.map((t) => t.id).toSet();
    final List<String> newTags = [...recipe.tags.where((id) => !courseTagIds.contains(id)), tag.id];
    if (newTags.length == recipe.tags.length && recipe.tags.contains(tag.id)) return;
    await DatabaseMgr().localMgr.updateRecipe(recipe.id, RecipeUpdate(id: recipe.id, tags: newTags));
  }
}
