part of '../screens.dart';

class MenuItemFormScreen extends StatefulWidget {
  const MenuItemFormScreen({
    super.key,
    required this.restaurant,
    this.existing,
  });

  final RestaurantModel restaurant;
  final MenuItemModel? existing;

  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}
