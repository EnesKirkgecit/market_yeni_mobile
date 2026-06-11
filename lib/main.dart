import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'controllers/app_controller.dart';
import 'firebase_options.dart';
import 'services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LowStockNotificationService.instance.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppController()..restoreSession(),
      child: const MotusMarketApp(),
    ),
  );
}
