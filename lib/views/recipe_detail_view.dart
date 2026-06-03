import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../services/api_service.dart';

class RecipeDetailView extends StatefulWidget {
  final int recipeId;
  const RecipeDetailView({super.key, required this.recipeId});

  @override
  State<RecipeDetailView> createState() => _RecipeDetailViewState();
}

class _RecipeDetailViewState extends State<RecipeDetailView> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late Future<Recipe> _recipeFuture;
  
  // Explicit Animation-ის პარამეტრები
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _recipeFuture = _apiService.fetchRecipeDetails(widget.recipeId);
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Recipe>(
        future: _recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrangeAccent));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final recipe = snapshot.data!;
          _animationController.forward(); // ვიწყებთ ანიმაციას მონაცემების ჩატვირთვისთანავე

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: Colors.deepOrangeAccent,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(recipe.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 5, color: Colors.black45)])),
                  background: Hero(
                    tag: 'recipe-image-${recipe.id}',
                    child: Image.network(recipe.image, fit: BoxFit.cover),
                  ),
                ),
              ),
              
              // დეტალური ინფორმაციის ბლოკი
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // მოკლე სტატისტიკის პანელი
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoTile(Icons.timer, '${recipe.prepTimeMinutes + recipe.cookTimeMinutes} mins', 'Total Time'),
                            _buildInfoTile(Icons.restaurant, '${recipe.servings}', 'Servings'),
                            _buildInfoTile(Icons.room_service, recipe.cuisine, 'Cuisine'),
                          ],
                        ),
                        const Divider(height: 32),
                        
                        // ინგრედიენტები
                        const Text('Ingredients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
                        const SizedBox(height: 8),
                        ...recipe.ingredients.map((ingredient) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(child: Text(ingredient, style: const TextStyle(fontSize: 16))),
                            ],
                          ),
                        )),
                        
                        const Divider(height: 32),
                        
                        // ინსტრუქცია
                        const Text('Instructions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
                        const SizedBox(height: 8),
                        ...recipe.instructions.asMap().entries.map((entry) {
                          int idx = entry.key + 1;
                          String step = entry.value;
                          return Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.deepOrangeAccent.shade100,
                                  child: Text('$idx', style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(step, style: const TextStyle(fontSize: 16, height: 1.4))),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.deepOrangeAccent, size: 28),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}