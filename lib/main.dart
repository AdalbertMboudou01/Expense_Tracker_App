import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/expense_service.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpenseService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion de Dépenses',
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}
