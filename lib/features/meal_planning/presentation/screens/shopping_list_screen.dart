import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../../../core/services/shopping_list_service.dart';
import '../../../recipes/presentation/providers/recipe_provider.dart';
import '../../domain/models/shopping_list_item.dart';
import '../providers/meal_plan_provider.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingListItem> _shoppingList = [];

  @override
  void initState() {
    super.initState();
    _generateShoppingList();
  }

  void _generateShoppingList() {
    final mealPlans = context.read<MealPlanProvider>().currentWeekMealPlans;
    final recipes = context.read<RecipeProvider>().recipes;

    setState(() {
      _shoppingList = ShoppingListService.generateShoppingList(mealPlans, recipes);
    });
  }

  void _copyToClipboard() {
    final uncheckedItems = _shoppingList.where((item) => !item.isChecked);

    if (uncheckedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No items to copy')),
      );
      return;
    }

    final text = uncheckedItems.map((item) {
      return '• ${item.ingredient}';
    }).join('\n');

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shopping list copied to clipboard')),
    );
  }

  void _shareShoppingList() {
    final uncheckedItems = _shoppingList.where((item) => !item.isChecked);

    if (uncheckedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No items to share')),
      );
      return;
    }

    final text = 'Shopping List:\n\n${uncheckedItems.map((item) {
          return '• ${item.ingredient}';
        }).join('\n')}';

    // In a real app, you'd use share_plus package here
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shopping list copied (share feature coming soon)')),
    );
  }

  Widget _buildSubtitle(ShoppingListItem item) {
    if (item.recipeOccurrences.isEmpty) {
      return const SizedBox.shrink();
    }

    // Build detailed text showing each recipe and how many times
    final List<String> details = [];
    item.recipeOccurrences.forEach((recipeName, count) {
      if (count > 1) {
        details.add('$recipeName (×$count)');
      } else {
        details.add(recipeName);
      }
    });

    return Text(
      details.join(', '),
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey.shade600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkedCount = _shoppingList.where((item) => item.isChecked).length;
    final totalCount = _shoppingList.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_shoppingList.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: _copyToClipboard,
              tooltip: 'Copy to clipboard',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareShoppingList,
              tooltip: 'Share',
            ),
          ],
        ],
      ),
      body: _shoppingList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No meal plans for this week',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add meals to your planner to generate a shopping list',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Progress indicator
                if (totalCount > 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.orange.shade50,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$checkedCount of $totalCount items',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: totalCount > 0 ? checkedCount / totalCount : 0,
                                backgroundColor: Colors.grey.shade300,
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                              ),
                            ],
                          ),
                        ),
                        if (checkedCount > 0)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                for (var item in _shoppingList) {
                                  item.isChecked = false;
                                }
                              });
                            },
                            child: const Text('Clear All'),
                          ),
                      ],
                    ),
                  ),
                // Shopping list items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _shoppingList.length,
                    itemBuilder: (context, index) {
                      final item = _shoppingList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CheckboxListTile(
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.ingredient,
                                  style: TextStyle(
                                    decoration: item.isChecked
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: item.isChecked ? Colors.grey : Colors.black,
                                  ),
                                ),
                              ),
                              if (item.count > 1)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '×${item.count}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: _buildSubtitle(item),
                          value: item.isChecked,
                          onChanged: (value) {
                            setState(() {
                              item.isChecked = value ?? false;
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
