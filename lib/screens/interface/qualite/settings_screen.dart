
// lib/screens/quality/settings_screen.dart
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.settings_rounded, size: 80, color: Color(0xFF8899A6)),
            SizedBox(height: 20),
            Text(
              "إعدادات النظام (PARAMÈTRES)",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            SizedBox(height: 10),
            Text(
              "إعدادات المستخدمين، الأذونات، والتخصيص.",
              style: TextStyle(fontSize: 16, color: Color(0xFF8899A6)),
            ),
          ],
        ),
      ),
    );
  }
}