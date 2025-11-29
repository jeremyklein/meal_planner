import 'package:dio/dio.dart';
import '../auth/auth_service.dart';
import 'api_config.dart';
import '../../features/meal_planning/domain/models/meal_plan.dart';

class MealPlanApiService {
  static final MealPlanApiService instance = MealPlanApiService._init();
  MealPlanApiService._init();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    sendTimeout: ApiConfig.sendTimeout,
  ));

  final AuthService _authService = AuthService.instance;

  // Get all meal plans from server (optionally filtered by date range)
  Future<List<MealPlan>> getAllMealPlans({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
      }

      final response = await _dio.get(
        ApiConfig.mealPlansEndpoint,
        queryParameters: queryParams,
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => _mealPlanFromJson(json)).toList();
      }

      throw Exception('Failed to load meal plans');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Create meal plan on server
  Future<MealPlan> createMealPlan(MealPlan mealPlan) async {
    try {
      final response = await _dio.post(
        ApiConfig.mealPlansEndpoint,
        data: _mealPlanToJson(mealPlan),
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 201) {
        return _mealPlanFromJson(response.data);
      }

      throw Exception('Failed to create meal plan');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Update meal plan on server
  Future<MealPlan> updateMealPlan(MealPlan mealPlan) async {
    try {
      final response = await _dio.put(
        '${ApiConfig.mealPlansEndpoint}${mealPlan.id}/',
        data: _mealPlanToJson(mealPlan),
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode == 200) {
        return _mealPlanFromJson(response.data);
      }

      throw Exception('Failed to update meal plan');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Delete meal plan on server
  Future<void> deleteMealPlan(int id) async {
    try {
      final response = await _dio.delete(
        '${ApiConfig.mealPlansEndpoint}$id/',
        options: Options(headers: _authService.getAuthHeaders()),
      );

      if (response.statusCode != 204) {
        throw Exception('Failed to delete meal plan');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Convert MealPlan to JSON for API
  Map<String, dynamic> _mealPlanToJson(MealPlan mealPlan) {
    return {
      'recipe': mealPlan.recipeId,
      'date': mealPlan.date.toIso8601String().split('T')[0],
      'meal_type': mealPlan.mealType.index,
      'servings': mealPlan.servings,
    };
  }

  // Convert JSON from API to MealPlan
  MealPlan _mealPlanFromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['id'],
      recipeId: json['recipe'],
      date: DateTime.parse(json['date']),
      mealType: MealType.values[json['meal_type']],
      servings: json['servings'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
