import 'package:flutter/material.dart';

class AppRouter {
  static Future<T?> push<T>(BuildContext context, Widget screen) {
    return Navigator.of(
      context,
    ).push<T>(MaterialPageRoute(builder: (_) => screen));
  }

  static Future<T?> replace<T>(BuildContext context, Widget screen) {
    return Navigator.of(
      context,
    ).pushReplacement<T, T>(MaterialPageRoute(builder: (_) => screen));
  }
}
