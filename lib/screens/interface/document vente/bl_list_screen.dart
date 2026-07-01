import 'package:flutter/material.dart';

class BlListScreen extends StatelessWidget {
  const BlListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des BL")),
      body: const Center(child: Text("صفحة قائمة وصولات التسليم")),
    );
  }
}