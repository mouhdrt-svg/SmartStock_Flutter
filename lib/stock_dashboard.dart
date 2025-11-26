// lib/stock_dashboard.dart
import 'package:flutter/material.dart';

class StockDashboard extends StatelessWidget {
  const StockDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // --- بداية التصحيح ---
    // تم تنظيم تعريف القائمة بشكل صحيح
    final List<Map<String, dynamic>> kpis = [
      {
        "icon": Icons.inventory_2_rounded,
        "label": "Total Produits",
        "value": "1,234",
        "change": "+12%",
        "isPositive": true,
        "color": const Color(0xFF2196F3)
      },
      {
        "icon": Icons.warning_amber_rounded,
        "label": "Alertes Stock",
        "value": "23",
        "change": "-8%",
        "isPositive": false, // تم التعديل لتجربة اللون الأحمر
        "color": const Color(0xFFFF9800)
      },
      {
        "icon": Icons.attach_money_rounded,
        "label": "Valeur Totale",
        "value": "452K DA",
        "change": "+18%",
        "isPositive": true,
        "color": const Color(0xFF4CAF50)
      },
      {
        "icon": Icons.trending_up_rounded,
        "label": "Rotation",
        "value": "87%",
        "change": "+5%",
        "isPositive": true,
        "color": const Color(0xFF9C27B0)
      },
    ];
    // --- نهاية التصحيح ---

    // نحدد عدد الأعمدة بناءً على عرض الشاشة
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = (screenWidth > 1200) ? 4 : 2; // 4 أعمدة للشاشات الكبيرة جداً
    final double childAspectRatio = (screenWidth > 600) ? 1.1 : 1.3; // تعديل النسبة لتناسب المحتوى

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF2C3E50)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Dashboard Stock",
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded, color: Color(0xFF2C3E50)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Vue d'ensemble",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 20),
            // استخدام المتغيرات التي عرفناها في الأعلى
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kpis.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount, // عدد أعمدة ديناميكي
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: childAspectRatio, // نسبة عرض إلى ارتفاع ديناميكية
              ),
              itemBuilder: (context, index) {
                final item = kpis[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (item['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: item['color'] as Color,
                              size: 20,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: (item['isPositive'] as bool)
                                  ? const Color(0xFFE8F5E9) // أخضر فاتح
                                  : const Color(0xFFFFEBEE), // أحمر فاتح
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item['change'] as String,
                              style: TextStyle(
                                color: (item['isPositive'] as bool)
                                    ? const Color(0xFF388E3C) // أخضر أغمق
                                    : const Color(0xFFD32F2F), // أحمر أغمق
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        item['value'] as String,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text(
              "Activités Récentes",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            _buildActivityCard(
              Icons.add_box_rounded,
              "Nouveau produit ajouté",
              "Pompe à eau - Il y a 2h",
              const Color(0xFF4CAF50),
            ),
            _buildActivityCard(
              Icons.warning_amber_rounded,
              "Stock faible détecté",
              "Tuyau 16mm - Il y a 5h",
              const Color(0xFFFF9800),
            ),
            _buildActivityCard(
              Icons.local_shipping_rounded,
              "Livraison reçue",
              "Commande #1234 - Hier",
              const Color(0xFF2196F3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(IconData icon, String title, String subtitle, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[400], size: 16),
        ],
      ),
    );
  }
}
