import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() => runApp(const BusWatchApp());

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusWatch Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E6FB8)),
      ),
      home: const HomeScreen(),
    );
  }
}
