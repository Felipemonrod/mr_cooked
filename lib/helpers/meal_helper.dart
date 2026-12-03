import '../models/meal.dart';
import '../persistencia/favorite_helper.dart';
import '../persistencia/rejected_helper.dart';
import '../services/meal_service.dart';
import 'auth_helper.dart';

class MealHelper {
  final MealService _service = MealService();
  final FavoriteHelper _favoriteHelper = FavoriteHelper();
  final RejectedHelper _rejectedHelper = RejectedHelper();
  final AuthHelper _authHelper = AuthHelper();
  static const String _letters = 'abcdefghijklmnopqrstuvwxyz';

  static const Map<String, String> categories = {
    'Beef': 'Carne',
    'Breakfast': 'Café da manhã',
    'Chicken': 'Frango',
    'Dessert': 'Sobremesa',
    'Goat': 'Cabra',
    'Lamb': 'Cordeiro',
    'Miscellaneous': 'Diversos',
    'Pasta': 'Massas',
    'Pork': 'Porco',
    'Seafood': 'Frutos do mar',
    'Side': 'Acompanhamentos',
    'Starter': 'Entradas',
    'Vegan': 'Vegano',
    'Vegetarian': 'Vegetariano',
  };

  // Realiza um For pegando da const letter e pesquisa todas as receitas de A a Z
  Future<List<Meal>> getFeed({String? category}) async {
    if (category != null) {
      final meals = await _service.filterByCategory(category);
      return _removeSeen(meals);
    }

    for (var letter in _letters.split('')) {
      final meals = await _service.searchByLetter(letter);
      final unseen = await _removeSeen(meals);

      if (unseen.isNotEmpty) {
        return unseen;
      }
    }
    return [];
  }

  // Tira da lista as receitas que o usu já favoritou ou rejeitou
  Future<List<Meal>> _removeSeen(List<Meal> meals) async {
    final rejectedIds = await getRejectedIds();
    final favorites = await getFavorites(); 
    final favoriteIds = favorites.map((meal) => meal.id).toSet();

    return meals
        .where(
          (meal) =>
              !rejectedIds.contains(meal.id) && !favoriteIds.contains(meal.id),
        )
        .toList();
  }

  // rejeitadas do usuário logado
  Future<Set<String>> getRejectedIds() async {
    final userId = await _authHelper.getSessionUserId();
    if (userId == null) return {};
    return _rejectedHelper.getIds(userId);
  }

  // Valide se tem preparo e ingrediente
  Future<Meal> getDetails(Meal meal) async {
    if (meal.instructions != null) {
      return meal;
    }

    final fullMeal = await _service.lookupMeal(meal.id);
    return fullMeal ?? meal;
  }

  // Get de favoritar
  Future<void> favorite(Meal meal) async {
    final userId = await _authHelper.getSessionUserId();
    if (userId == null) return;
    await _favoriteHelper.save(meal, userId);
  }

  Future<List<Meal>> getFavorites() async {
    final userId = await _authHelper.getSessionUserId();
    if (userId == null) return [];
    return _favoriteHelper.getAll(userId);
  }

  // Get de rejeicao
  Future<void> reject(Meal meal) async {
    final userId = await _authHelper.getSessionUserId();
    if (userId == null) return;
    await _rejectedHelper.save(meal.id, userId);
  }

  Future<void> unfavorite(Meal meal) async {
    final userId = await _authHelper.getSessionUserId();
    if (userId == null) return;
    await _favoriteHelper.delete(meal.id, userId);
  }

  // Get Categoria
  Future<String?> getTopCategory() async {
    
    final favorites = await getFavorites();

    final Map<String, int> count = {};
    for (var meal in favorites) {
      if (meal.category != null) {
        // qtd vezes cada categoria aparece
        count[meal.category!] = (count[meal.category!] ?? 0) + 1;
      }
    }
    String? top;
    int max = 0;
    for (var entry in count.entries) {
      if (entry.value > max) {
        max = entry.value;
        top = entry.key;
      }
    }

    return top;
  }

  // Get recomações sem vizualizações
  Future<List<Meal>> getRecommendations() async {
    final category = await getTopCategory();
    if (category == null) return [];

    final meals = await _service.filterByCategory(category);
    return _removeSeen(meals);
  }
}
