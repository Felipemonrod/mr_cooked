import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealService {
    static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  
  // Busca principal 
  Future<List<Meal>> searchByLetter (String letter) async {
    final url = Uri.parse('$baseUrl/search.php?f=$letter');
    final response = await http.get(url);

    List<Meal> meals = [];

    if (response.statusCode == 200){
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List? list = body['meals'];

        if(list != null){
          for (var item in list) {
            meals.add(Meal.fromJson(item));
          }
        }
      }
    return meals;
  }

  Future<List<Meal>> filterByCategory(String category) async {
    final url = Uri.parse('$baseUrl/filter.php?c=$category');
    final response = await http.get(url);

    List<Meal> meals = [];

    if(response.statusCode == 200){
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List? list = body['meals'];
      if (list != null) {
        for (var item in list) {
          item['strCategory'] = category;
          meals.add(Meal.fromJson(item));
        }
      }
    } 
  return meals;
  }

  // Get uma receita pelo id
  Future<Meal?> lookupMeal(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List? list = body['meals'];

      if (list != null && list.isNotEmpty) {
        return Meal.fromJson(list.first);
      }
    }

    return null;
  }
}