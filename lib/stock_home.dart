import 'package:flutter/material.dart';

class StockHomeScreen extends StatelessWidget {
  const StockHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gestion du Stock")),
      body: const Center(child: Text("Bienvenue dans la section Stock 👋")),
    );
  }
}