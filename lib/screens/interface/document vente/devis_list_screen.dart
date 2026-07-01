import 'package:flutter/material.dart';

class DevisListScreen extends StatelessWidget {
  const DevisListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des Devis")),
      body: const Center(child: Text("صفحة قائمة عروض الأسعار")),
    );
  }
}