import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/main.dart';

void main() {
  testWidgets('App loads with bottom navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the bottom navigation is present
    expect(find.byType(NavigationBar), findsOneWidget);

    // Wait for all async operations to complete
    await tester.pumpAndSettle();
  });

  testWidgets('Can navigate between tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Tap on Meal Plan tab in the bottom navigation
    final mealPlanTab = find.widgetWithText(NavigationDestination, 'Meal Plan');
    await tester.tap(mealPlanTab);
    await tester.pumpAndSettle();

    // Verify we're on the Meal Planner screen
    expect(find.text('Meal Planner'), findsOneWidget);
  });
}
