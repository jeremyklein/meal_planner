import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/auth/auth_service.dart';
import 'core/sync/sync_provider.dart';
import 'features/recipes/presentation/providers/recipe_provider.dart';
import 'features/recipes/presentation/screens/recipe_list_screen.dart';
import 'features/meal_planning/presentation/providers/meal_plan_provider.dart';
import 'features/meal_planning/presentation/screens/meal_planner_screen.dart';
import 'features/meal_planning/presentation/screens/shopping_list_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AuthService
  await AuthService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) => MealPlanProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
      ],
      child: MaterialApp(
        title: 'Meal Planner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        initialRoute: AuthService.instance.isAuthenticated ? '/' : '/login',
        routes: {
          '/': (context) => const HomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/recipes': (context) => const RecipeListScreen(),
          '/meal-planner': (context) => const MealPlannerScreen(),
          '/shopping-list': (context) => const ShoppingListScreen(),
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    RecipeListScreen(),
    MealPlannerScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load recipes when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipes();

      // Trigger initial sync if authenticated
      if (AuthService.instance.isAuthenticated) {
        context.read<SyncProvider>().syncAll();
      }
    });
  }

  Future<void> _showAccountMenu() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(AuthService.instance.username ?? 'User'),
              subtitle: const Text('Account'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.sync),
              title: const Text('Sync Now'),
              onTap: () {
                Navigator.pop(context, 'sync');
              },
            ),
            Consumer<SyncProvider>(
              builder: (context, syncProvider, child) {
                if (syncProvider.lastSyncTime != null) {
                  final lastSync = syncProvider.lastSyncTime!;
                  final now = DateTime.now();
                  final diff = now.difference(lastSync);

                  String timeAgo;
                  if (diff.inMinutes < 1) {
                    timeAgo = 'Just now';
                  } else if (diff.inHours < 1) {
                    timeAgo = '${diff.inMinutes}m ago';
                  } else if (diff.inDays < 1) {
                    timeAgo = '${diff.inHours}h ago';
                  } else {
                    timeAgo = '${diff.inDays}d ago';
                  }

                  return ListTile(
                    dense: true,
                    title: Text(
                      'Last synced: $timeAgo',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context, 'logout');
              },
            ),
          ],
        ),
      ),
    );

    if (result == 'logout' && mounted) {
      await AuthService.instance.logout();
      if (mounted) {
        context.read<SyncProvider>().clearSyncState();
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } else if (result == 'sync' && mounted) {
      context.read<SyncProvider>().syncAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Sync status indicator
          Consumer<SyncProvider>(
            builder: (context, syncProvider, child) {
              if (syncProvider.status == SyncStatus.syncing) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              IconData icon;
              Color? color;
              if (!syncProvider.isOnline) {
                icon = Icons.cloud_off;
                color = Colors.grey;
              } else if (syncProvider.status == SyncStatus.error) {
                icon = Icons.cloud_off;
                color = Colors.red;
              } else {
                icon = Icons.cloud_done;
                color = Colors.green;
              }

              return IconButton(
                icon: Icon(icon, color: color),
                onPressed: _showAccountMenu,
                tooltip: syncProvider.isOnline ? 'Account' : 'Offline',
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today),
            label: 'Meal Plan',
          ),
        ],
      ),
    );
  }
}
