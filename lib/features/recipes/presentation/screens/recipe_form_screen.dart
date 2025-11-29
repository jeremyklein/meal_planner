import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../domain/models/ingredient.dart';
import '../../domain/models/recipe.dart';
import '../providers/recipe_provider.dart';

class _IngredientInput {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  String unit;

  _IngredientInput({
    required this.nameController,
    required this.quantityController,
    this.unit = 'cup',
  });

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
  }
}

class RecipeFormScreen extends StatefulWidget {
  final int? recipeId;

  const RecipeFormScreen({super.key, this.recipeId});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _cookTimeController = TextEditingController();
  final _servingsController = TextEditingController();

  final List<_IngredientInput> _ingredientInputs = [];
  final List<TextEditingController> _instructionControllers = [];

  bool _isLoading = false;
  Recipe? _existingRecipe;

  @override
  void initState() {
    super.initState();
    _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    if (widget.recipeId != null) {
      setState(() => _isLoading = true);
      final recipe = await context.read<RecipeProvider>().getRecipe(widget.recipeId!);
      if (recipe != null && mounted) {
        setState(() {
          _existingRecipe = recipe;
          _nameController.text = recipe.name;
          _descriptionController.text = recipe.description;
          _prepTimeController.text = recipe.prepTimeMinutes.toString();
          _cookTimeController.text = recipe.cookTimeMinutes.toString();
          _servingsController.text = recipe.servings.toString();

          // Load ingredients
          for (final ingredient in recipe.ingredients) {
            _ingredientInputs.add(_IngredientInput(
              nameController: TextEditingController(text: ingredient.name),
              quantityController: TextEditingController(text: ingredient.quantity.toString()),
              unit: ingredient.unit,
            ));
          }

          // Load instructions
          for (final instruction in recipe.instructions) {
            final controller = TextEditingController(text: instruction);
            _instructionControllers.add(controller);
          }
        });
      }
      setState(() => _isLoading = false);
    } else {
      // Start with one empty ingredient and instruction
      _addIngredientField();
      _addInstructionField();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _servingsController.dispose();
    for (final input in _ingredientInputs) {
      input.dispose();
    }
    for (final controller in _instructionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addIngredientField() {
    setState(() {
      _ingredientInputs.add(_IngredientInput(
        nameController: TextEditingController(),
        quantityController: TextEditingController(),
      ));
    });
  }

  void _removeIngredientField(int index) {
    setState(() {
      _ingredientInputs[index].dispose();
      _ingredientInputs.removeAt(index);
    });
  }

  void _addInstructionField() {
    setState(() {
      _instructionControllers.add(TextEditingController());
    });
  }

  void _removeInstructionField(int index) {
    setState(() {
      _instructionControllers[index].dispose();
      _instructionControllers.removeAt(index);
    });
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredientInputs
        .where((input) =>
            input.nameController.text.trim().isNotEmpty &&
            input.quantityController.text.trim().isNotEmpty)
        .map((input) => Ingredient(
              name: input.nameController.text.trim(),
              quantity: double.tryParse(input.quantityController.text.trim()) ?? 0,
              unit: input.unit,
            ))
        .toList();

    final instructions = _instructionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ingredient')),
      );
      return;
    }

    if (instructions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one instruction')),
      );
      return;
    }

    final now = DateTime.now();
    final recipe = Recipe(
      id: _existingRecipe?.id,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      ingredients: ingredients,
      instructions: instructions,
      prepTimeMinutes: int.parse(_prepTimeController.text),
      cookTimeMinutes: int.parse(_cookTimeController.text),
      servings: int.parse(_servingsController.text),
      createdAt: _existingRecipe?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _isLoading = true);

    try {
      if (_existingRecipe == null) {
        await context.read<RecipeProvider>().addRecipe(recipe);
      } else {
        await context.read<RecipeProvider>().updateRecipe(recipe);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _existingRecipe == null
                  ? 'Recipe created successfully'
                  : 'Recipe updated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving recipe: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildIngredientRow(int index) {
    final input = _ingredientInputs[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quantity field
          SizedBox(
            width: 70,
            child: TextFormField(
              controller: input.quantityController,
              decoration: const InputDecoration(
                labelText: 'Qty',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Unit dropdown
          SizedBox(
            width: 90,
            child: DropdownButtonFormField<String>(
              value: input.unit,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
              items: IngredientUnit.commonUnits.map((unit) {
                return DropdownMenuItem(
                  value: unit,
                  child: Text(unit, style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  input.unit = value ?? 'cup';
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          // Ingredient name field
          Expanded(
            child: TextFormField(
              controller: input.nameController,
              decoration: InputDecoration(
                labelText: 'Ingredient ${index + 1}',
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          // Remove button
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            color: Colors.red,
            onPressed: () => _removeIngredientField(index),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_existingRecipe == null ? 'Add Recipe' : 'Edit Recipe'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Recipe Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a recipe name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Time and servings row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _prepTimeController,
                          decoration: const InputDecoration(
                            labelText: 'Prep (min)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _cookTimeController,
                          decoration: const InputDecoration(
                            labelText: 'Cook (min)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _servingsController,
                          decoration: const InputDecoration(
                            labelText: 'Servings',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Ingredients section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ingredients',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle),
                        onPressed: _addIngredientField,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._ingredientInputs.asMap().entries.map((entry) {
                    return _buildIngredientRow(entry.key);
                  }),
                  const SizedBox(height: 24),

                  // Instructions section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Instructions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle),
                        onPressed: _addInstructionField,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._instructionControllers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final controller = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: controller,
                              decoration: InputDecoration(
                                labelText: 'Step ${index + 1}',
                                border: const OutlineInputBorder(),
                              ),
                              maxLines: 3,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            color: Colors.red,
                            onPressed: () => _removeInstructionField(index),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),

                  // Save button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveRecipe,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _existingRecipe == null ? 'Create Recipe' : 'Update Recipe',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
