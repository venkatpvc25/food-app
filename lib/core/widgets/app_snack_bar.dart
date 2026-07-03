import 'package:flutter/material.dart';

void showSuccessSnackBar(BuildContext context, String message) {
  _showSnackBar(context, message, backgroundColor: Colors.green.shade700);
}

void showErrorSnackBar(BuildContext context, String message) {
  _showSnackBar(context, message, backgroundColor: Colors.red.shade700);
}

void showInfoSnackBar(BuildContext context, String message) {
  _showSnackBar(context, message);
}

void _showSnackBar(
  BuildContext context,
  String message, {
  Color? backgroundColor,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
}
