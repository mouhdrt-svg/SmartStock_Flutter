import 'package:flutter/material.dart';

class FactureListScreen extends StatelessWidget {
  const FactureListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des Factures")),
      body: const Center(child: Text("صفحة قائمة الفواتير")),
    );
  }
}