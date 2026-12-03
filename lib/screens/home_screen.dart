import 'package:flutter/material.dart';
import '../helpers/meal_helper.dart';
import '../models/meal.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/swipe_meal_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealHelper _helper = MealHelper();
  late Future<List<Meal>> _futureMeals;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    Provider.of<FavoritesProvider>(context, listen: false).load();
    _futureMeals = _helper.getFeed();
  }

  // Se Acabar recitas chama a proxima letra
  void _reloadIfEmpty(List<Meal> meals) {
    if (meals.isEmpty) {
      setState(() {
        _futureMeals = _helper.getFeed(category: _selectedCategory);
      });
    }
  }

  void _selectCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _futureMeals = _helper.getFeed(category: category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menu
      appBar: const CustomAppBar(
        title: 'Mr Cooked',
        showFavorites: true,
        showRecommendations: true,
        showLogout: true,
      ),

      // Corpo
      body: Column(
        children: [
          _buildCategoryChips(),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _futureMeals,
              builder: (context, snapshot) {
                // Verifica se ouve algum erro
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Erro ao carregar receitas: ${snapshot.error}'),
                  );
                }

                // Valida se tem dados
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final meals = snapshot.data!;

                if (meals.isEmpty) {
                  return const Center(
                    child: Text(
                      'Você já viu todas as receitas daqui!\nTente outra categoria.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                // retorna receitas
                return ListView.builder(
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];

                    return SwipeMealCard(
                      meal: meal,
                      onFavorite: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final favorites = Provider.of<FavoritesProvider>(
                          context,
                          listen: false,
                        );

                        setState(() {
                          meals.remove(meal);
                        });
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              '${meal.name} adicionada aos favoritos!',
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 1),
                          ),
                        );

                        await favorites.add(meal);
                        _reloadIfEmpty(meals);
                      },
                      onRemove: () async {
                        setState(() {
                          meals.remove(meal);
                        });
                        await _helper.reject(meal);
                        _reloadIfEmpty(meals);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        children: [
          // Card dos filtros 
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: const Text('Todas'),
              selected: _selectedCategory == null,
              onSelected: (_) => _selectCategory(null),
            ),
          ),

          // Um card para cada categoria do Map
          ...MealHelper.categories.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(entry.value),
                selected: _selectedCategory == entry.key,
                onSelected: (_) => _selectCategory(entry.key),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
