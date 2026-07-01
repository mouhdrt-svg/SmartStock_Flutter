// lib/screens/quality/nonconformities_screen.dart
import 'package:flutter/material.dart';

class NonconformitiesScreen extends StatelessWidget {
  const NonconformitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 80, color: Colors.red),
            SizedBox(height: 20),
            Text(
              "سجل حالات عدم المطابقة (NON-CONFORMITÉS)",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            SizedBox(height: 10),
            Text(
              "عرض وتحرير سجلات عدم المطابقة والإجراءات التصحيحية.",
              style: TextStyle(fontSize: 16, color: Color(0xFF8899A6)),
            ),
          ],
        ),
      ),
    );
  }
}