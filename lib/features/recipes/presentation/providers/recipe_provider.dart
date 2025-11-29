import 'package:flutter/foundation.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../domain/models/recipe.dart';

class RecipeProvider extends ChangeNotifier {
  final RecipeRepository _repository;
  List<Recipe> _recipes = [];
  bool _isLoading = false;
  String? _error;

  RecipeProvider({RecipeRepository? repository})
      : _repository = repository ?? RecipeRepository();

  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all recipes
  Future<void> loadRecipes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _repository.readAll();
    } catch (e) {
      _error = 'Failed to load recipes: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new recipe
  Future<void> addRecipe(Recipe recipe) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdRecipe = await _repository.create(recipe);
      _recipes.insert(0, createdRecipe);
    } catch (e) {
      _error = 'Failed to add recipe: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing recipe
  Future<void> updateRecipe(Recipe recipe) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.update(recipe);
      final index = _recipes.indexWhere((r) => r.id == recipe.id);
      if (index != -1) {
        _recipes[index] = recipe;
      }
    } catch (e) {
      _error = 'Failed to update recipe: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a recipe
  Future<void> deleteRecipe(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.delete(id);
      _recipes.removeWhere((recipe) => recipe.id == id);
    } catch (e) {
      _error = 'Failed to delete recipe: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search recipes by name
  Future<void> searchRecipes(String query) async {
    if (query.isEmpty) {
      await loadRecipes();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _repository.searchByName(query);
    } catch (e) {
      _error = 'Failed to search recipes: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get a single recipe by ID
  Future<Recipe?> getRecipe(int id) async {
    try {
      return await _repository.readById(id);
    } catch (e) {
      _error = 'Failed to get recipe: $e';
      notifyListeners();
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
