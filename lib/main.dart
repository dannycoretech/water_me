import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const WaterMeApp());
}

class WaterMeApp extends StatelessWidget {
  const WaterMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Me',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
