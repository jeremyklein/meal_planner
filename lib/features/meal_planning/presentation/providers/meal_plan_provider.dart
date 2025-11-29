import 'package:flutter/foundation.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../domain/models/meal_plan.dart';

class MealPlanProvider extends ChangeNotifier {
  final MealPlanRepository _repository;
  List<MealPlan> _mealPlans = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedWeekStart = _getWeekStart(DateTime.now());

  MealPlanProvider({MealPlanRepository? repository})
      : _repository = repository ?? MealPlanRepository();

  List<MealPlan> get mealPlans => _mealPlans;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedWeekStart => _selectedWeekStart;

  // Get the start of the week (Monday)
  static DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day).subtract(
      Duration(days: weekday - 1),
    );
  }

  // Get meal plans for current week
  List<MealPlan> get currentWeekMealPlans {
    final weekEnd = _selectedWeekStart.add(const Duration(days: 7));
    return _mealPlans.where((plan) {
      return plan.dateOnly.isAtSameMomentAs(_selectedWeekStart) ||
          (plan.dateOnly.isAfter(_selectedWeekStart) &&
              plan.dateOnly.isBefore(weekEnd));
    }).toList();
  }

  // Get meal plans for a specific date and meal type
  MealPlan? getMealPlan(DateTime date, MealType mealType) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    try {
      return _mealPlans.firstWhere(
        (plan) =>
            plan.dateOnly.isAtSameMomentAs(dateOnly) &&
            plan.mealType == mealType,
      );
    } catch (e) {
      return null;
    }
  }

  // Load meal plans for the selected week
  Future<void> loadWeekMealPlans() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final weekEnd = _selectedWeekStart.add(const Duration(days: 7));
      _mealPlans = await _repository.getByDateRange(_selectedWeekStart, weekEnd);
    } catch (e) {
      _error = 'Failed to load meal plans: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a meal plan
  Future<void> addMealPlan(MealPlan mealPlan) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if there's already a meal plan for this date/mealType
      final existing = getMealPlan(mealPlan.date, mealPlan.mealType);
      if (existing != null) {
        // Remove the existing one first
        await _repository.delete(existing.id!);
        _mealPlans.removeWhere((p) => p.id == existing.id);
      }

      final created = await _repository.create(mealPlan);
      _mealPlans.add(created);
    } catch (e) {
      _error = 'Failed to add meal plan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update a meal plan
  Future<void> updateMealPlan(MealPlan mealPlan) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.update(mealPlan);
      final index = _mealPlans.indexWhere((p) => p.id == mealPlan.id);
      if (index != -1) {
        _mealPlans[index] = mealPlan;
      }
    } catch (e) {
      _error = 'Failed to update meal plan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a meal plan
  Future<void> deleteMealPlan(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.delete(id);
      _mealPlans.removeWhere((plan) => plan.id == id);
    } catch (e) {
      _error = 'Failed to delete meal plan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Go to next week
  void nextWeek() {
    _selectedWeekStart = _selectedWeekStart.add(const Duration(days: 7));
    loadWeekMealPlans();
  }

  // Go to previous week
  void previousWeek() {
    _selectedWeekStart = _selectedWeekStart.subtract(const Duration(days: 7));
    loadWeekMealPlans();
  }

  // Go to current week
  void goToCurrentWeek() {
    _selectedWeekStart = _getWeekStart(DateTime.now());
    loadWeekMealPlans();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
