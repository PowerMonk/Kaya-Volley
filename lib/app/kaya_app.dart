import 'package:flutter/material.dart';

import '../features/live_match/data/match_repository.dart';
import '../features/live_match/live_match_screen.dart';
import 'kaya_theme.dart';

class KayaApp extends StatelessWidget {
  const KayaApp({required this.matchRepository, super.key});

  final MatchRepository matchRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaya Volley',
      debugShowCheckedModeBanner: false,
      theme: KayaTheme.light(),
      home: LiveMatchScreen(repository: matchRepository),
    );
  }
}
