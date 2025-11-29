from django.db import models
from django.contrib.auth.models import User


class Recipe(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='recipes')
    name = models.CharField(max_length=200)
    description = models.TextField()
    ingredients = models.TextField()  # Stored as delimited string (|||)
    instructions = models.TextField()  # Stored as delimited string (|||)
    prep_time_minutes = models.IntegerField()
    cook_time_minutes = models.IntegerField()
    servings = models.IntegerField()
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-updated_at']

    def __str__(self):
        return self.name


class MealPlan(models.Model):
    MEAL_TYPE_CHOICES = [
        (0, 'Breakfast'),
        (1, 'Lunch'),
        (2, 'Dinner'),
        (3, 'Snack'),
    ]

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='meal_plans')
    recipe = models.ForeignKey(Recipe, on_delete=models.CASCADE)
    date = models.DateField()
    meal_type = models.IntegerField(choices=MEAL_TYPE_CHOICES)
    servings = models.IntegerField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['date', 'meal_type']
        unique_together = ['user', 'date', 'meal_type']

    def __str__(self):
        return f"{self.recipe.name} - {self.date} ({self.get_meal_type_display()})"
