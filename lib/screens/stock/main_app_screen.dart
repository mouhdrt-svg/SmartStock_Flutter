import 'package:flutter/material.dart';
// الاستيراد الصحيح
import 'inventory_scan_screen.dart';
import 'inventory_api_service.dart'; // هذا الاستيراد يتم وضعه هنا للوضوح

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainAppScreen());
}

class MainAppScreen extends StatelessWidget {
  const MainAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartstock Inventory',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        fontFamily: 'Roboto',
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      // الواجهة الرئيسية هي شاشة المسح
      home: const InventoryScanScreen(
        userAuthToken: "ks9d8f7h9j2k3l4m5n6o7p8q", // توكن افتراضي
      ),
    );
  }
}