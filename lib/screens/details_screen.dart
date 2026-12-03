import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';
import '../helpers/meal_helper.dart';

class DetailsScreen extends StatefulWidget {
  final Meal meal;

  const DetailsScreen({super.key, required this.meal});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final MealHelper _helper = MealHelper();
  late Future<Meal> _futureDetails;

  @override
  void initState() {
    super.initState();
    _futureDetails = _helper.getDetails(widget.meal);
  }

  static const _sectionStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;

    return Scaffold(
      appBar: CustomAppBar(title: meal.name),

      body: ListView(
        children: [
          Image.network(meal.thumb, height: 250, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(meal.info, style: const TextStyle(color: AppColors.primary)),
                const SizedBox(height: 20),

                FutureBuilder<Meal>(
                  future: _futureDetails,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Não foi possível carregar os detalhes.');
                    }

                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final fullMeal = snapshot.data!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ingredientes', style: _sectionStyle),
                        const SizedBox(height: 8),
                        ...fullMeal.ingredients.map((item) => Text('• $item')),
                        const SizedBox(height: 20),

                        const Text('Modo de preparo', style: _sectionStyle),
                        const SizedBox(height: 8),
                        Text(fullMeal.instructions ??
                            'Modo de preparo não disponível.'),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'rejected'),
                  icon: const Icon(Icons.close),
                  label: const Text('Rejeitar'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Consumer<FavoritesProvider>(
                  builder: (context, favorites, child) {
                    final saved = favorites.isFavorite(meal);
                    return ElevatedButton.icon(
                      onPressed: () {
                        if (saved) {
                          favorites.remove(meal);
                        } else {
                          favorites.add(meal);
                        }
                      },
                      icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                      label: Text(saved ? 'Salva' : 'Favoritar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}