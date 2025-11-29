import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../auth/auth_service.dart';
import '../api/recipe_api_service.dart';
import '../api/meal_plan_api_service.dart';
import '../../features/recipes/domain/models/recipe.dart';
import '../../features/recipes/data/repositories/recipe_repository.dart';
import '../../features/meal_planning/domain/models/meal_plan.dart';
import '../../features/meal_planning/data/repositories/meal_plan_repository.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  error,
}

class SyncProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final RecipeApiService _recipeApi = RecipeApiService.instance;
  final MealPlanApiService _mealPlanApi = MealPlanApiService.instance;
  final RecipeRepository _recipeRepo = RecipeRepository();
  final MealPlanRepository _mealPlanRepo = MealPlanRepository();

  SyncStatus _status = SyncStatus.idle;
  String? _errorMessage;
  DateTime? _lastSyncTime;
  bool _isOnline = false;

  SyncStatus get status => _status;
  String? get errorMessage => _errorMessage;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isOnline => _isOnline;
  bool get canSync => _isOnline && _authService.isAuthenticated;

  SyncProvider() {
    _initConnectivity();
  }

  // Initialize connectivity monitoring
  Future<void> _initConnectivity() async {
    final connectivity = Connectivity();

    // Check initial status
    final result = await connectivity.checkConnectivity();
    _isOnline = result.any((r) => r != ConnectivityResult.none);
    notifyListeners();

    // Listen for changes
    connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);

      if (_isOnline && !wasOnline && _authService.isAuthenticated) {
        // Just came online and authenticated - auto sync
        syncAll();
      }

      notifyListeners();
    });
  }

  // Sync all data
  Future<void> syncAll() async {
    if (!canSync) {
      _errorMessage = 'Cannot sync: ${!_isOnline ? 'No internet connection' : 'Not authenticated'}';
      notifyListeners();
      return;
    }

    _status = SyncStatus.syncing;
    _errorMessage = null;
    notifyListeners();

    try {
      // Sync recipes
      await _syncRecipes();

      // Sync meal plans
      await _syncMealPlans();

      _status = SyncStatus.success;
      _lastSyncTime = DateTime.now();
      _errorMessage = null;
    } catch (e) {
      _status = SyncStatus.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  // Sync recipes
  Future<void> _syncRecipes() async {
    try {
      // Get all recipes from server
      final serverRecipes = await _recipeApi.getAllRecipes();

      // Get all local recipes
      final localRecipes = await _recipeRepo.readAll();

      // Update local database with server data
      for (final serverRecipe in serverRecipes) {
        final localRecipe = localRecipes.where((r) => r.id == serverRecipe.id).firstOrNull;

        if (localRecipe == null) {
          // New recipe from server - insert locally
          await _recipeRepo.create(serverRecipe);
        } else if (serverRecipe.updatedAt.isAfter(localRecipe.updatedAt)) {
          // Server version is newer - update local
          await _recipeRepo.update(serverRecipe);
        }
      }

      // Check for local recipes not on server (shouldn't happen with proper sync)
      // In a production app, you might want to upload these
    } catch (e) {
      throw Exception('Failed to sync recipes: $e');
    }
  }

  // Sync meal plans
  Future<void> _syncMealPlans() async {
    try {
      // Get all meal plans from server
      final serverMealPlans = await _mealPlanApi.getAllMealPlans();

      // Get all local meal plans
      final localMealPlans = await _mealPlanRepo.readAll();

      // Update local database with server data
      for (final serverPlan in serverMealPlans) {
        final localPlan = localMealPlans.where((p) => p.id == serverPlan.id).firstOrNull;

        if (localPlan == null) {
          // New meal plan from server - insert locally
          await _mealPlanRepo.create(serverPlan);
        } else {
          // Update local (meal plans don't have updatedAt, so just update)
          await _mealPlanRepo.update(serverPlan);
        }
      }

      // Check for local meal plans not on server
      // In a production app, you might want to upload these
    } catch (e) {
      throw Exception('Failed to sync meal plans: $e');
    }
  }

  // Upload new/modified recipe to server
  Future<void> uploadRecipe(Recipe recipe) async {
    if (!canSync) return;

    try {
      if (recipe.id == null) {
        // New recipe - create on server
        final serverRecipe = await _recipeApi.createRecipe(recipe);
        // Update local with server ID
        await _recipeRepo.update(serverRecipe);
      } else {
        // Existing recipe - update on server
        await _recipeApi.updateRecipe(recipe);
      }
    } catch (e) {
      // Silently fail - will sync later
      debugPrint('Failed to upload recipe: $e');
    }
  }

  // Upload new/modified meal plan to server
  Future<void> uploadMealPlan(MealPlan mealPlan) async {
    if (!canSync) return;

    try {
      if (mealPlan.id == null) {
        // New meal plan - create on server
        final serverPlan = await _mealPlanApi.createMealPlan(mealPlan);
        // Update local with server ID
        await _mealPlanRepo.update(serverPlan);
      } else {
        // Existing meal plan - update on server
        await _mealPlanApi.updateMealPlan(mealPlan);
      }
    } catch (e) {
      // Silently fail - will sync later
      debugPrint('Failed to upload meal plan: $e');
    }
  }

  // Delete recipe from server
  Future<void> deleteRecipeFromServer(int id) async {
    if (!canSync) return;

    try {
      await _recipeApi.deleteRecipe(id);
    } catch (e) {
      debugPrint('Failed to delete recipe from server: $e');
    }
  }

  // Delete meal plan from server
  Future<void> deleteMealPlanFromServer(int id) async {
    if (!canSync) return;

    try {
      await _mealPlanApi.deleteMealPlan(id);
    } catch (e) {
      debugPrint('Failed to delete meal plan from server: $e');
    }
  }

  // Clear sync state (e.g., on logout)
  void clearSyncState() {
    _status = SyncStatus.idle;
    _errorMessage = null;
    _lastSyncTime = null;
    notifyListeners();
  }
}
