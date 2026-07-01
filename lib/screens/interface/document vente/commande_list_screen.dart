import 'package:flutter/material.dart';

class CommandeListScreen extends StatelessWidget {
  const CommandeListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des Commandes")),
      body: const Center(child: Text("صفحة قائمة الطلبيات")),
    );
  }
}