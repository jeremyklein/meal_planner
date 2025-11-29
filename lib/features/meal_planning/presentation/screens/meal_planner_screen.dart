import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../recipes/domain/models/recipe.dart';
import '../../../recipes/presentation/providers/recipe_provider.dart';
import '../../domain/models/meal_plan.dart';
import '../providers/meal_plan_provider.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealPlanProvider>().loadWeekMealPlans();
    });
  }

  Future<void> _selectRecipeForMeal(
    BuildContext context,
    DateTime date,
    MealType mealType,
  ) async {
    final recipes = context.read<RecipeProvider>().recipes;

    if (recipes.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No recipes available. Please create a recipe first.'),
          ),
        );
      }
      return;
    }

    final selectedRecipe = await showModalBottomSheet<Recipe>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select ${mealType.displayName}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      title: Text(
                        recipe.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            recipe.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('${recipe.totalTimeMinutes} min'),
                              const SizedBox(width: 16),
                              Icon(Icons.people, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('${recipe.servings} servings'),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.add_circle, color: Colors.orange),
                      onTap: () => Navigator.pop(context, recipe),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selectedRecipe != null && context.mounted) {
      final mealPlan = MealPlan(
        recipeId: selectedRecipe.id!,
        date: date,
        mealType: mealType,
        servings: selectedRecipe.servings,
        createdAt: DateTime.now(),
      );
      await context.read<MealPlanProvider>().addMealPlan(mealPlan);
    }
  }

  Color _getMealTypeColor(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast:
        return Colors.amber;
      case MealType.lunch:
        return Colors.green;
      case MealType.dinner:
        return Colors.deepOrange;
      case MealType.snack:
        return Colors.purple;
    }
  }

  IconData _getMealTypeIcon(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast:
        return Icons.breakfast_dining;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.coffee;
    }
  }

  Widget _buildMealSlot(
    BuildContext context,
    DateTime date,
    MealType mealType,
    MealPlan? mealPlan,
  ) {
    final recipes = context.watch<RecipeProvider>().recipes;
    Recipe? recipe;

    if (mealPlan != null) {
      try {
        recipe = recipes.firstWhere((r) => r.id == mealPlan.recipeId);
      } catch (e) {
        // Recipe not found
      }
    }

    final mealColor = _getMealTypeColor(mealType);
    final hasRecipe = recipe != null;

    return InkWell(
      onTap: () => _selectRecipeForMeal(context, date, mealType),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: hasRecipe ? mealColor.withOpacity(0.1) : Colors.grey[50],
          border: Border.all(
            color: hasRecipe ? mealColor.withOpacity(0.3) : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: hasRecipe ? mealColor.withOpacity(0.15) : Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(11),
                  topRight: Radius.circular(11),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getMealTypeIcon(mealType),
                    size: 16,
                    color: mealColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      mealType.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: mealColor.withOpacity(0.9),
                      ),
                    ),
                  ),
                  if (mealPlan != null)
                    InkWell(
                      onTap: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Remove Meal'),
                            content: Text(
                              'Remove ${recipe?.name ?? 'this meal'} from ${mealType.displayName.toLowerCase()}?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && context.mounted) {
                          context.read<MealPlanProvider>().deleteMealPlan(mealPlan.id!);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: recipe != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.people_outline, size: 12, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${mealPlan!.servings}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.schedule, size: 12, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${recipe.totalTimeMinutes}m',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Add meal',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCard(BuildContext context, DateTime date) {
    final mealPlanProvider = context.watch<MealPlanProvider>();
    final now = DateTime.now();
    final isToday = date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: 160,
      child: Column(
        children: [
          // Day header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isToday ? Colors.deepOrange : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('EEE').format(date),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isToday ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM d').format(date),
                  style: TextStyle(
                    fontSize: 12,
                    color: isToday ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Meals
          Expanded(
            child: ListView(
              children: [
                _buildMealSlot(
                  context,
                  date,
                  MealType.breakfast,
                  mealPlanProvider.getMealPlan(date, MealType.breakfast),
                ),
                _buildMealSlot(
                  context,
                  date,
                  MealType.lunch,
                  mealPlanProvider.getMealPlan(date, MealType.lunch),
                ),
                _buildMealSlot(
                  context,
                  date,
                  MealType.dinner,
                  mealPlanProvider.getMealPlan(date, MealType.dinner),
                ),
                _buildMealSlot(
                  context,
                  date,
                  MealType.snack,
                  mealPlanProvider.getMealPlan(date, MealType.snack),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mealPlanProvider = context.watch<MealPlanProvider>();
    final weekStart = mealPlanProvider.selectedWeekStart;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.pushNamed(context, '/shopping-list');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Week navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: mealPlanProvider.previousWeek,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(weekStart),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: mealPlanProvider.goToCurrentWeek,
                        icon: const Icon(Icons.today, size: 16),
                        label: const Text('Today'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: mealPlanProvider.nextWeek,
                ),
              ],
            ),
          ),
          // Week grid
          Expanded(
            child: mealPlanProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    color: Colors.grey[50],
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(12),
                      children: List.generate(
                        7,
                        (index) => _buildDayCard(
                          context,
                          weekStart.add(Duration(days: index)),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
