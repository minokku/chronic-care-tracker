import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app_router.dart';
import 'theme.dart';
import 'services/notifications_service.dart';
import 'services/med_service.dart';
import 'services/health_metrics_service.dart';
import 'services/profile_service.dart';
import 'services/symptom_service.dart';
import 'services/water_service.dart';
import 'services/step_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // IMPORTANT: after running 'flutterfire configure', uncomment:
  // import 'firebase_options.dart';  (add at top of file)
  // and change line below to:
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Firebase.initializeApp();

  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox(MedService.boxName),
    Hive.openBox(HealthMetricsService.boxName),
    Hive.openBox(ProfileService.boxName),
    Hive.openBox(SymptomService.boxName),
    Hive.openBox(WaterService.boxName),
    Hive.openBox(StepService.boxName),
  ]);

  await NotificationsService().init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Chronic Care Tracker',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
