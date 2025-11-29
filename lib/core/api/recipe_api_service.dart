import 'package:dio/dio.dart';
import '../auth/auth_service.dart';
import 'api_config.dart';
import '../../features/recipes/domain/models/recipe.dart';
import '../../features/recipes/domain/models/ingredient.dart';

class RecipeApiService {
  static final RecipeApiService instance = RecipeApiService._init();
  RecipeApiService._init();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    sendTimeout: ApiConfig.sendTimeout,
  ));

  final AuthService _authService = AuthService.instance;

  // Get all recipes from server
  Future<List<Recipe>> getAllRecipes() async {
    try {
      final response = await _dio.get(
        ApiConfig.recipesEndpoint,
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => _recipeFromJson(json)).toList();
      }

      throw Exception('Failed to load recipes');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Create recipe on server
  Future<Recipe> createRecipe(Recipe recipe) async {
    try {
      final response = await _dio.post(
        ApiConfig.recipesEndpoint,
        data: _recipeToJson(recipe),
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 201) {
        return _recipeFromJson(response.data);
      }

      throw Exception('Failed to create recipe');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Update recipe on server
  Future<Recipe> updateRecipe(Recipe recipe) async {
    try {
      final response = await _dio.put(
        '${ApiConfig.recipesEndpoint}${recipe.id}/',
        data: _recipeToJson(recipe),
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 200) {
        return _recipeFromJson(response.data);
      }

      throw Exception('Failed to update recipe');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Delete recipe on server
  Future<void> deleteRecipe(int id) async {
    try {
      final response = await _dio.delete(
        '${ApiConfig.recipesEndpoint}$id/',
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode != 204) {
        throw Exception('Failed to delete recipe');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Convert Recipe to JSON for API
  Map<String, dynamic> _recipeToJson(Recipe recipe) {
    return {
      'name': recipe.name,
      'description': recipe.description,
      'ingredients': recipe.ingredients.map((i) => i.toJsonString()).join('|||'),
      'instructions': recipe.instructions.join('|||'),
      'prep_time_minutes': recipe.prepTimeMinutes,
      'cook_time_minutes': recipe.cookTimeMinutes,
      'servings': recipe.servings,
    };
  }

  // Convert JSON from API to Recipe
  Recipe _recipeFromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      ingredients: (json['ingredients'] as String)
          .split('|||')
          .where((s) => s.isNotEmpty)
          .map((s) {
            try {
              return Ingredient.fromJsonString(s);
            } catch (e) {
              return Ingredient(name: s, quantity: 1, unit: 'piece');
            }
          })
          .toList(),
      instructions: (json['instructions'] as String).split('|||'),
      prepTimeMinutes: json['prep_time_minutes'],
      cookTimeMinutes: json['cook_time_minutes'],
      servings: json['servings'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
