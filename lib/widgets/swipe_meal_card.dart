import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../screens/details_screen.dart';
import 'meal_card.dart';

class SwipeMealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onRemove;
  final VoidCallback? onFavorite;

  const SwipeMealCard({
    super.key,
    required this.meal,
    required this.onRemove,
    this.onFavorite,
  });

  Future<void> _openDetails(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(meal: meal)),
    );
    if (result == 'rejected') {
      onRemove();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(

      // Chave "Unica" por card
      key: ValueKey(meal.id),
      direction: onFavorite == null
          ? DismissDirection.endToStart
          : DismissDirection.horizontal,
      // background fav
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Icon(Icons.favorite, color: Colors.white, size: 36),
      ),
      // background de rejeicao
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.close, color: Colors.white, size: 36),
      ),

      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          onFavorite!();
        } else {
          onRemove();
        }
      },
      
      child: GestureDetector(
        onTap: () => _openDetails(context),
        child: MealCard(meal: meal),
      ),
    );
  }
}
