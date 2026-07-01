// lib/screens/quality/certifications_screen.dart
import 'package:flutter/material.dart';

class CertificationsScreen extends StatelessWidget {
  const CertificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_rounded, size: 80, color: Colors.blue),
            SizedBox(height: 20),
            Text(
              "إدارة الشهادات (CERTIFICATIONS)",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            SizedBox(height: 10),
            Text(
              "تتبع شهادات ISO وصلاحيتها.",
              style: TextStyle(fontSize: 16, color: Color(0xFF8899A6)),
            ),
          ],
        ),
      ),
    );
  }
}