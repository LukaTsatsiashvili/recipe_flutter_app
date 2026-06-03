import 'package:dio/dio.dart';
import '../models/recipe_model.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));

  // რეცეპტების სიის წამოღება
  Future<List<Recipe>> fetchRecipes() async {
    try {
      final response = await _dio.get('/recipes');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['recipes'];
        return data.map((json) => Recipe.fromJson(json)).toList();
      }
      throw Exception('Failed to load recipes');
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }

  // კონკრეტული რეცეპტის დეტალების წამოღება (ID-ით)
  Future<Recipe> fetchRecipeDetails(int id) async {
    try {
      final response = await _dio.get('/recipes/$id');
      if (response.statusCode == 200) {
        return Recipe.fromJson(response.data);
      }
      throw Exception('Failed to load recipe details');
    } catch (e) {
      throw Exception('Error fetching details: $e');
    }
  }
}