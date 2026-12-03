import '../persistencia/favorite_helper.dart';

class Meal {
  final String id; 
  final String name; 
  final String thumb;
  final String? category;
  final String? area;
  final String? instructions;
  final List<String> ingredients;

  Meal(
    {
      required this.id,
      required this.name,
      required this.thumb,
      this.category,
      this.area,
      this.instructions,
      this.ingredients = const [],
    }
  );

  factory Meal.fromJson(Map<String,dynamic> json){
      final List<String> ingredients = [];
      for (int i = 0; i <= 20; i++) {
        final ingredient = json['strIngredient$i'];
        final measure = json['strMeasure$i'];
        if(ingredient != null && ingredient.toString().trim().isNotEmpty){
            ingredients.add('${measure ?? ''} $ingredient'.trim());
        }
      }

    return Meal(
      id: json['idMeal'], 
      name: json['strMeal'], 
      thumb: json['strMealThumb'],
      category: json['strCategory'],
      area: json['strArea'],
      instructions: json['strInstructions'],
      ingredients: ingredients,
    );
  }

  String get info {
    final partes = <String>[];
    if (category != null) partes.add(category!);
    if (area != null) partes.add(area!);
    return partes.join(' - ');
  }

  // transforma ojeto para map o qual é salvo no banco
  Map<String, dynamic> toMap(){
    return{
      FavoriteHelper.idColumn: id,
      FavoriteHelper.nameColumn: name,
      FavoriteHelper.thumbColumn: thumb,
      FavoriteHelper.categoryColumn: category,
      FavoriteHelper.areaColumn: area,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map){
    return Meal(
      id: map[FavoriteHelper.idColumn],
      name: map[FavoriteHelper.nameColumn],
      thumb: map[FavoriteHelper.thumbColumn],
      category: map[FavoriteHelper.categoryColumn],
      area: map[FavoriteHelper.areaColumn],
    );
  }
}