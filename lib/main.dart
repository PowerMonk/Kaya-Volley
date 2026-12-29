import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/kaya_app.dart';
import 'features/live_match/data/db/app_database.dart';
import 'features/live_match/data/drift_match_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final database = AppDatabase();
  runApp(KayaApp(matchRepository: DriftMatchRepository(database)));
}
