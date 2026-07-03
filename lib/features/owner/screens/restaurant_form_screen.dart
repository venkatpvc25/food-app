part of '../screens.dart';

class RestaurantFormScreen extends StatefulWidget {
  const RestaurantFormScreen({super.key, this.existing});

  final RestaurantModel? existing;

  @override
  State<RestaurantFormScreen> createState() => _RestaurantFormScreenState();
}
