from rest_framework import serializers
from django.contrib.auth.models import User
from .models import Recipe, MealPlan


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id', 'username', 'email']


class RecipeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Recipe
        fields = ['id', 'name', 'description', 'ingredients', 'instructions',
                  'prep_time_minutes', 'cook_time_minutes', 'servings',
                  'created_at', 'updated_at']
        read_only_fields = ['created_at', 'updated_at']


class MealPlanSerializer(serializers.ModelSerializer):
    recipe_name = serializers.CharField(source='recipe.name', read_only=True)

    class Meta:
        model = MealPlan
        fields = ['id', 'recipe', 'recipe_name', 'date', 'meal_type',
                  'servings', 'created_at']
        read_only_fields = ['created_at']
