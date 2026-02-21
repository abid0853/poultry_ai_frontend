import 'package:flutter/material.dart';
import 'package:poultry_shield_ai/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poultry Shield AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // We use Teal as the primary color for an "Agricultural/Nature" feel
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
