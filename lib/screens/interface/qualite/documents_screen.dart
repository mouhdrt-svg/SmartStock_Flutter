// lib/screens/quality/documents_screen.dart
import 'package:flutter/material.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded, size: 80, color: Colors.indigo),
            SizedBox(height: 20),
            Text(
              "إدارة الوثائق (DOCUMENTS)",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            SizedBox(height: 10),
            Text(
              "نظام إدارة الوثائق والمستندات الخاصة بالجودة.",
              style: TextStyle(fontSize: 16, color: Color(0xFF8899A6)),
            ),
          ],
        ),
      ),
    );
  }
}