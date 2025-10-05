import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'features/notification/providers/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('vi_VN', null);
  await bootstrap();
  await LocalNotificationService.initialize();
  runApp(const ProviderScope(child: App()));
}

// Move notification permission request to the relevant feature's UI with user context and explanation.
