import 'package:flutter/material.dart';

import '../features/live_match/live_match_screen.dart';
import 'kaya_theme.dart';

class KayaApp extends StatelessWidget {
  const KayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaya Volley',
      debugShowCheckedModeBanner: false,
      theme: KayaTheme.light(),
      home: const LiveMatchScreen(),
    );
  }
}
