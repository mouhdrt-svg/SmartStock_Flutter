// lib/screens/amdec_processus_screen.dart
import 'package:flutter/material.dart';
import '../detail/amdec_form_screen.dart';
import '../detail/amdec_table_screen.dart';
import '../detail/amdec_export_screen.dart';

class AmdecProcessusScreen extends StatefulWidget {
  const AmdecProcessusScreen({super.key});

  @override
  State<AmdecProcessusScreen> createState() => _AmdecProcessusScreenState();
}

class _AmdecProcessusScreenState extends State<AmdecProcessusScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color appBarColor = Color(0xFF282C3E);
    const Color tabIndicatorColor = Color(0xFFE57373);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: const Text("AMDEC Processus"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: tabIndicatorColor,
          tabs: const [
            Tab(text: "Formulaire"),
            Tab(text: "Tableau"),
            Tab(text: "Export"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          AmdecScreen(),   // ربط صفحة الفورم
          AmdecTableScreen(),  // ربط صفحة الجدول
          AmdecExportScreen(), // ربط صفحة التصدير
        ],
      ),
    );
  }
}
