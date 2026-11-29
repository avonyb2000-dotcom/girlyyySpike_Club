import 'package:flutter/material.dart';

import 'data/db_helper.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper.database; // open (or create) the SQLite database
  runApp(const SpikeClubApp());
}

class SpikeClubApp extends StatelessWidget {
  const SpikeClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spike Club',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const WelcomeScreen(),
    );
  }
}
