import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:food_order_app/firebase_options.dart';

import 'app.dart';
import 'core/logging/app_logger.dart';
import 'core/storage/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  AppLogger.info('Bootstrapping application', name: 'main');
  final tokenStorage = await TokenStorage.create();
  AppLogger.info('Token storage ready, launching app', name: 'main');
  runApp(FoodOrderApp(tokenStorage: tokenStorage));
}
