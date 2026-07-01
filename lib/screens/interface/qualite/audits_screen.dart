// lib/screens/quality/audits_screen.dart
import 'package:flutter/material.dart';

class AuditsScreen extends StatelessWidget {
  const AuditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 80, color: Color(0xFF5532A5)),
            SizedBox(height: 20),
            Text(
              "قائمة عمليات التدقيق (AUDITS)",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            SizedBox(height: 10),
            Text(
              "جدول يضم التدقيقات المخططة والمكتملة.",
              style: TextStyle(fontSize: 16, color: Color(0xFF8899A6)),
            ),
          ],
        ),
      ),
    );
  }
}