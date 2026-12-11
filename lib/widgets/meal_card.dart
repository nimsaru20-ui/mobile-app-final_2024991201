import 'package:flutter/material.dart';
import '../models/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),

        leading: Image.network(
          meal.image,
          width: 85,
          height: 85,
          loadingBuilder: (context, child, loadingProgress) {
  if (loadingProgress == null) return child;

  return const SizedBox(
    width: 85,
    height: 85,
    child: Center(
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
},
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.restaurant,
              size: 50,
            );
          },
        ),

        title: Text(
          meal.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
        ),

        onTap: onTap,
      ),
    );
  }
}
