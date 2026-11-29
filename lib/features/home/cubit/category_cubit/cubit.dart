import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/database_services.dart';
import '../../../../core/services/session_manager.dart';
import '../../../../model/category_model.dart';
import 'states.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final DatabaseService _databaseService;

  CategoryCubit(this._databaseService) : super(CategoryInitial());

  /// Loads the categories of the open vault. Pass `showLoading: false` to
  /// refresh without a loading flicker.
  Future<void> loadCategories({bool showLoading = true}) async {
    try {
      if (showLoading || state is! CategoryLoaded) emit(CategoryLoading());
      final userId = SessionManager.currentVaultUserId;
      final profileTag = SessionManager.currentSessionProfileTag;
      if (userId == null) throw Exception("User not logged in.");
      final categories = await _databaseService.getCategories(userId, profileTag);
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }

  /// Creates a category in the open vault and returns its id.
  Future<int?> addCategory(String name) async {
    try {
      // Use the open vault, so categories made during a decoy session belong
      // to the decoy profile.
      final userId = SessionManager.currentVaultUserId ?? await SessionManager.getUserId();
      if (userId == null) throw Exception("User not logged in.");
      final profileTag = SessionManager.currentSessionProfileTag;
      final newCategory = Category(userId: userId, name: name.trim(), profileTag: profileTag);
      final id = await _databaseService.insertCategory(newCategory);
      await loadCategories(showLoading: false);
      return id;
    } catch (e) {
      emit(CategoryFailure(e.toString()));
      return null;
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _databaseService.updateCategory(category);
    } finally {
      await loadCategories(showLoading: false);
    }
  }

  /// Deletes a category. Its accounts are removed by the database cascade.
  Future<void> deleteCategory(int categoryId) async {
    try {
      await _databaseService.deleteCategory(categoryId);
    } finally {
      await loadCategories(showLoading: false);
    }
  }

  /// Moves a category. [newIndex] is the final position of the item, already
  /// adjusted for its removal (the `onReorderItem` convention).
  Future<void> reorderCategories(int oldIndex, int newIndex) async {
    final currentState = state;
    if (currentState is! CategoryLoaded) return;

    final categories = List<Category>.from(currentState.categories);
    final item = categories.removeAt(oldIndex);
    categories.insert(newIndex.clamp(0, categories.length), item);

    for (int i = 0; i < categories.length; i++) {
      categories[i] = categories[i].copyWith(categoryOrder: i);
    }

    // Update the UI right away, then save.
    emit(CategoryLoaded(categories));
    await _databaseService.updateCategoryOrder(categories);
  }

  Future<void> deleteMultipleCategories(Set<int> categoryIds) async {
    try {
      await _databaseService.deleteCategoriesBatch(categoryIds.toList());
    } finally {
      await loadCategories(showLoading: false);
    }
  }
}
