import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../viewmodels/recipe_viewmodel.dart';
import 'recipe_detail_view.dart';

class RecipeListView extends StatefulWidget {
  const RecipeListView({super.key});

  @override
  State<RecipeListView> createState() => _RecipeListViewState();
}

class _RecipeListViewState extends State<RecipeListView> {
  final RecipeViewModel _viewModel = RecipeViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.loadRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delicious Recipes', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ანიმაცია Loading-ისთვის
                  Lottie.network(
                    'https://assets9.lottiefiles.com/packages/lf20_ykb8p9io.json',
                    width: 200,
                    height: 200,
                  ),
                  const Text('Fetching recipes...', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          }

          if (_viewModel.errorMessage.isNotEmpty) {
            return Center(child: Text(_viewModel.errorMessage, style: const TextStyle(color: Colors.red)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _viewModel.recipes.length,
            itemBuilder: (context, index) {
              final recipe = _viewModel.recipes[index];
              
              // თითოეული ელემენტი ჩნდება მცირე ეფექტით
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 400 + (index * 50)),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RecipeDetailView(recipeId: recipe.id),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // სურათი ზემოდან ანიმაციით
                        Hero(
                          tag: 'recipe-image-${recipe.id}',
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                            child: Image.network(
                              recipe.image,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      recipe.name,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star, size: 16, color: Colors.amber),
                                        const SizedBox(width: 4),
                                        Text('${recipe.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.public, size: 16, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(recipe.cuisine),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.speed, size: 16, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(recipe.difficulty),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.local_fire_department, size: 16, color: Colors.redAccent),
                                      const SizedBox(width: 4),
                                      Text('${recipe.caloriesPerServing} kcal'),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}