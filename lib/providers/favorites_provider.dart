import 'package:flutter/foundation.dart';
import '../helpers/meal_helper.dart';
import '../models/meal.dart';

class FavoritesProvider extends ChangeNotifier{
  final MealHelper _helper = MealHelper();

  // Listada de Favoritos / estado
  List<Meal> _favorites = [];

  // Getter
  List<Meal> get favorites => _favorites;
  int get count => _favorites.length;

  bool isFavorite(Meal meal){
    return _favorites.any((m)=> m.id == meal.id);
  }

  // Funções de alteração de estado
  Future<void> load() async{
    _favorites = await _helper.getFavorites();
    notifyListeners();
  }

  Future<void> add(Meal meal) async {
    if (isFavorite(meal)) return;
    _favorites.add(meal);
    notifyListeners();
    await _helper.favorite(meal);
  }

  Future<void> remove(Meal meal) async{
    _favorites.removeWhere((m)=> m.id == meal.id);
    notifyListeners();
    await _helper.unfavorite(meal);
  }

}
