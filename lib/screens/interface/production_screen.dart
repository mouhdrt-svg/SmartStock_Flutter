import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // ضروري للتعرف على نسخة الويب

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  final Color backgroundColor = const Color(0xFF1B263B);
  final Color surfaceColor = const Color(0xFF283A59);

  // 🚀 الدالة النهائية: تدعم الويب، الأندرويد، وحل مشكلة الكاش
  Future<void> _openCMFTraceApp() async {
    // 1. رابط الـ Deep Link (للأندرويد فقط)
    final Uri appUrl = Uri.parse('cmftrace://dashboard');

    // 2. رابط الـ Web (مع إضافة timestamp لإجبار التحديث)
    final String version = DateTime.now().millisecondsSinceEpoch.toString();
    final Uri webFallbackUrl = Uri.parse('https://cmf-trace.web.app/?v=$version');

    try {
      // حالة (أ): إذا كنا نستخدم المتصفح (Web)
      if (kIsWeb) {
        debugPrint("نسخة ويب: فتح الرابط مباشرة...");
        await _launchWebUrl(webFallbackUrl);
        return; // الخروج من الدالة
      }

      // حالة (ب): إذا كنا نستخدم تطبيق أندرويد
      debugPrint("نسخة أندرويد: محاولة فتح التطبيق المثبت...");
      bool launched = await launchUrl(
        appUrl,
        mode: LaunchMode.externalApplication,
      );

      // إذا لم يجد التطبيق المثبت في الهاتف، يفتح الموقع
      if (!launched) {
        debugPrint("التطبيق غير مثبت، فتح رابط الويب كبديل...");
        await _launchWebUrl(webFallbackUrl);
      }
    } catch (e) {
      debugPrint("حدث خطأ، تحويل تلقائي للويب: $e");
      await _launchWebUrl(webFallbackUrl);
    }
  }

  // دالة مساعدة لفتح الروابط الخارجية
  Future<void> _launchWebUrl(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossible d'ouvrir le lien.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Production Manager",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _buildKpiCard("Efficacité", "87%", Icons.speed, Colors.cyan)),
                const SizedBox(width: 15),
                Expanded(child: _buildKpiCard("Production", "1,250", Icons.trending_up, Colors.greenAccent)),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Système de Traçabilité", style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),

            // زر الفتح الذكي (ويب + أندرويد)
            InkWell(
              onTap: _openCMFTraceApp,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sync_alt, color: Colors.white, size: 40),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("Lancer CMF Trace",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                          Text("App ou Web Automatique",
                              style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_new, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text("Opérations",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
              children: [
                _buildMenuCard("Ordres Fab.", Icons.assignment, Colors.blueAccent),
                _buildMenuCard("Besoins MRP", Icons.inventory_2, Colors.amber),
                _buildMenuCard("Qualité QC", Icons.verified, Colors.purpleAccent),
                _buildMenuCard("Machines", Icons.settings_suggest, Colors.tealAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}