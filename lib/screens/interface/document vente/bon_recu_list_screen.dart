import 'package:flutter/material.dart';

class BonRecuListScreen extends StatelessWidget {
  const BonRecuListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des Reçus")),
      body: const Center(child: Text("صفحة قائمة وصولات الاستلام")),
    );
  }
}