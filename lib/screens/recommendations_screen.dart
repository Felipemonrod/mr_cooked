import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/meal_helper.dart';
import '../models/meal.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/swipe_meal_card.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final MealHelper _helper = MealHelper();
  late Future<List<Meal>> _futureMeals;

  @override
  void initState() {
    super.initState();
    _futureMeals = _helper.getRecommendations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Recomendadas', showFavorites: true,),
      body: FutureBuilder<List<Meal>>(
        future: _futureMeals,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro ao carregar recomendações: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final meals = snapshot.data!;

          if (meals.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma recomendação por enquanto.\n'
                'Favorite algumas receitas para descobrirmos seu gosto ❤️',
                textAlign: TextAlign.center,
              ),
            );
          }

          return Column(
            children: [
              // Mostra de onde veio a recomendação
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Porque você curte ${meals.first.category}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];

                    return SwipeMealCard(
                      meal: meal,
                      onFavorite: () {
                        Provider.of<FavoritesProvider>(context, listen: false)
                            .add(meal);
                        setState(() {
                          meals.remove(meal);
                        });
                      },
                      onRemove: () {
                        setState(() {
                          meals.remove(meal);
                        });
                        _helper.reject(meal);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}