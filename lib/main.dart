// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/princip/firebase_options.dart';

// 🌍 استيراد الترجمة
import 'package:flutter_localizations/flutter_localizations.dart';

// 🛑 استيراد الكلاسات
import 'screens/princip/login_page.dart';
import 'screens/princip/dashboard_screen.dart';
import 'package:drm_ai/screens/stock/stock_main_page.dart';
import 'screens/interface/transport_screen.dart';
import 'screens/interface/client_dashboard_screen.dart';
import 'screens/interface/ventes_screen.dart';
import 'cote/suppliers_dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/interface/factures_screen.dart';
import 'cote/user_management_screen.dart';
import 'screens/interface/parametres_screen.dart';
import 'screens/interface/achats_screen.dart';
import 'screens/interface/rapports_screen.dart';
import 'screens/interface/litiges_screen.dart';
import 'screens/interface/crm_dashboard_screen.dart';
import 'cote/analytics_screen.dart';
import 'cote/products_page.dart';

// ═══════════════════════════════════════════════════════════════════════
// 🎨 ANIMATION ROUTES - دوال مساعدة للانتقالات المتحركة
// ═══════════════════════════════════════════════════════════════════════

class PageTransitionHelper {
  static Route slideFromRight(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: FadeTransition(opacity: animation, child: child));
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  static Route slideFromBottom(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  static Route fadeTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static Route scaleTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutBack;
        var scaleTween = Tween(begin: 0.8, end: 1.0).chain(CurveTween(curve: curve));
        return ScaleTransition(scale: animation.drive(scaleTween), child: FadeTransition(opacity: animation, child: child));
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  static Route rotationScaleTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        var rotateTween = Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut));
        return RotationTransition(turns: animation.drive(rotateTween), child: ScaleTransition(scale: animation, child: child));
      },
      transitionDuration: const Duration(milliseconds: 600),
    );
  }

  static Route slideFromLeft(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutQuart;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: FadeTransition(opacity: animation, child: child));
      },
      transitionDuration: const Duration(milliseconds: 450),
    );
  }

  static Route mixedTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const slideBegin = Offset(1.0, 0.0);
        const slideEnd = Offset.zero;
        var slideTween = Tween(begin: slideBegin, end: slideEnd).chain(CurveTween(curve: Curves.easeInOutCubic));
        var scaleTween = Tween(begin: 0.9, end: 1.0).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(position: animation.drive(slideTween), child: ScaleTransition(scale: animation.drive(scaleTween), child: FadeTransition(opacity: animation, child: child)));
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }
}

// 🎯 NAVIGATION HELPER
class NavigationHelper {
  static void navigateSlideRight(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.slideFromRight(page));
  static void navigateSlideBottom(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.slideFromBottom(page));
  static void navigateFade(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.fadeTransition(page));
  static void navigateScale(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.scaleTransition(page));
  static void navigateRotationScale(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.rotationScaleTransition(page));
  static void navigateMixed(BuildContext context, Widget page) => Navigator.push(context, PageTransitionHelper.mixedTransition(page));
  static void navigateAndReplace(BuildContext context, Widget page) => Navigator.pushReplacement(context, PageTransitionHelper.slideFromRight(page));
  static void navigateAndRemoveAll(BuildContext context, Widget page) => Navigator.pushAndRemoveUntil(context, PageTransitionHelper.fadeTransition(page), (route) => false);
}

// 🎨 ANIMATED PAGE WRAPPER
class AnimatedPageWrapper extends StatefulWidget {
  final Widget child;
  final Duration duration;
  const AnimatedPageWrapper({super.key, required this.child, this.duration = const Duration(milliseconds: 600)});
  @override
  State<AnimatedPageWrapper> createState() => _AnimatedPageWrapperState();
}

class _AnimatedPageWrapperState extends State<AnimatedPageWrapper> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _slideAnimation = Tween<Offset>(begin: const Offset(0.0, 0.05), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fadeAnimation, child: SlideTransition(position: _slideAnimation, child: widget.child));
  }
}

// --- تعريف الصفحات المؤقتة ---
class StockDashboard extends StatelessWidget { const StockDashboard({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Stock Dashboard"))); }
class StockListPage extends StatelessWidget { const StockListPage({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Stock List"))); }
class StockDetailsPage extends StatelessWidget { const StockDetailsPage({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Stock Details"))); }
class MouvementScreen extends StatelessWidget { const MouvementScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Mouvement"))); }
class InventaireScreen extends StatelessWidget { const InventaireScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Inventaire"))); }
class AnomaliesScreen extends StatelessWidget { const AnomaliesScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Anomalies"))); }
class RisquesScreen extends StatelessWidget { const RisquesScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Gestion des Risques"))); }
class FinanceScreen extends StatelessWidget { const FinanceScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Finance et Comptabilité"))); }
class QualiteScreen extends StatelessWidget { const QualiteScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Qualité et Certification"))); }
class ReportingScreen extends StatelessWidget { const ReportingScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Reporting Stratégique"))); }

// 🚀 MAIN APP
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const DRMAIApp());
}

class DRMAIApp extends StatelessWidget {
  const DRMAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DRM-AI',
      theme: ThemeData(
        primaryColor: const Color(0xFF4CAF50),
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: 'Cairo',
        useMaterial3: false,
      ),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4A148C), Color(0xFF8E24AA), Color(0xFF4DB6AC)],
            ),
          ),
          child: child,
        );
      },
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
      locale: const Locale('en'),
      home: const LoginPage(),
    );
  }
}

// --- الصفحات المتبقية ---
class ClientsPage extends StatelessWidget { const ClientsPage({super.key}); @override Widget build(BuildContext context) => AnimatedPageWrapper(child: Center(child: Text("Interface Clients", style: const TextStyle(fontSize: 30)))); }
class SuppliersPage extends StatelessWidget { const SuppliersPage({super.key}); @override Widget build(BuildContext context) => AnimatedPageWrapper(child: Center(child: Text("Interface Fournisseurs", style: const TextStyle(fontSize: 30)))); }
class UsersManagementPage extends StatelessWidget { const UsersManagementPage({super.key}); @override Widget build(BuildContext context) => AnimatedPageWrapper(child: Center(child: Text("Interface Gestion Utilisateurs", style: const TextStyle(fontSize: 30)))); }
class SettingsPage extends StatelessWidget { const SettingsPage({super.key}); @override Widget build(BuildContext context) => AnimatedPageWrapper(child: Center(child: Text("Interface Paramètres", style: const TextStyle(fontSize: 30)))); }

// ═══════════════════════════════════════════════════════════════════════
// 🎯 MODULE PAGE
// ═══════════════════════════════════════════════════════════════════════

class ModulePage extends StatelessWidget {
  final String moduleName;
  final IconData icon;
  final Color color;
  final String pageType;

  const ModulePage({super.key, required this.moduleName, required this.icon, required this.color, required this.pageType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: color,
        title: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(moduleName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: AnimatedPageWrapper(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(icon, size: 80, color: color),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              Text("Page $moduleName", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 15),
              const Text("Ajoutez ici le contenu spécifique de ce module.", style: TextStyle(fontSize: 16, color: Colors.black54), textAlign: TextAlign.center),
              const SizedBox(height: 30),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildButton(context, 'Slide Right', Icons.arrow_forward, () => NavigationHelper.navigateSlideRight(context, const StockDashboard()), color),
                  _buildButton(context, 'Slide Bottom', Icons.arrow_upward, () => NavigationHelper.navigateSlideBottom(context, const StockDashboard()), color),
                  _buildButton(context, 'Fade', Icons.blur_on, () => NavigationHelper.navigateFade(context, const StockDashboard()), color),
                  _buildButton(context, 'Scale', Icons.zoom_in, () => NavigationHelper.navigateScale(context, const StockDashboard()), color),
                  _buildButton(context, 'Mixed', Icons.auto_awesome, () => NavigationHelper.navigateMixed(context, const StockDashboard()), color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label, IconData icon, VoidCallback onPressed, Color color) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}