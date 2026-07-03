part of '../screens.dart';

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({
    super.key,
    required this.restaurant,
    this.existing,
  });

  final RestaurantModel restaurant;
  final CategoryModel? existing;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}
