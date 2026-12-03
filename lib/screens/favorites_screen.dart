import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/swipe_meal_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Receitas Salvas',
        showFavorites: false,
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, provider, child) {
          final favorites = provider.favorites;

          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                'Você ainda não salvou nenhuma receita.\n'
                'Arraste um card para a direita ❤️',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final meal = favorites[index];

              return SwipeMealCard(
                meal: meal,
                onRemove: () {
                  provider.remove(meal);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${meal.name} removida dos salvos'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
