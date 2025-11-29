from django.contrib import admin
from .models import Recipe, MealPlan


@admin.register(Recipe)
class RecipeAdmin(admin.ModelAdmin):
    list_display = ['name', 'user', 'servings', 'prep_time_minutes', 'cook_time_minutes', 'created_at']
    list_filter = ['user', 'created_at', 'updated_at']
    search_fields = ['name', 'description', 'ingredients']
    readonly_fields = ['created_at', 'updated_at']


@admin.register(MealPlan)
class MealPlanAdmin(admin.ModelAdmin):
    list_display = ['recipe', 'user', 'date', 'meal_type', 'servings', 'created_at']
    list_filter = ['user', 'date', 'meal_type']
    search_fields = ['recipe__name']
    readonly_fields = ['created_at']
