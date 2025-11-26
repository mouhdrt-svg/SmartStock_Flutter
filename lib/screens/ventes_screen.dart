import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
// 🛑 استيراد الملف الجديد للنافذة المنبثقة، تم التحديث إلى bon_commande.dart
import '../modals/bon_commande.dart'; // **تأكد من صحة هذا المسار**

class VentesScreen extends StatelessWidget {
  const VentesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // تم تغيير اتجاه النص إلى LTR ليتناسب مع اللغة الفرنسية
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        // 🚨 PreferredSize / AppBar لإضافة زر العودة والعنوان وشريط البحث/الأزرار
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0), // Espace suffisant pour l'en-tête
          child: AppBar(
            // **[تعديل: إزالة اللون البنفسجي واستبداله بالأبيض]**
            backgroundColor: Colors.white, // اللون الأبيض
            automaticallyImplyLeading: true, // Assure l'affichage التلقائي لزر الرجوع
            elevation: 1, // ظل خفيف لجعل الشريط يبرز قليلاً
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 10),
              child: Row(
                children: [
                  // 1. العنوان
                  const Text(
                    "Gestion des Ventes et Commandes",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const Spacer(),
                  // 2. شريط البحث
                  SizedBox(
                    width: 250,
                    child: TextField(
                      textAlign: TextAlign.right, // المحاذاة اليمنى مناسبة للبحث
                      decoration: InputDecoration(
                        hintText: "...Rechercher une commande ou une facture",
                        prefixIcon: const Icon(Icons.search, size: 20),
                        filled: true,
                        fillColor: Colors.grey.shade100, // لون خلفية خفيف ليتناسب مع الأبيض
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // 🌟🌟🌟 3. زر إنشاء Bon de Commande الجديد (بالأزرق) 🌟🌟🌟
                  ElevatedButton.icon(
                    onPressed: () {
                      // عند الضغط، تظهر النافذة المنبثقة
                      showDialog(
                        context: context,
                        builder: (context) => const NewCommandeDialog(),
                      );
                    },
                    icon: const Icon(Icons.description, size: 18), // أيقونة وثيقة/فاتورة
                    label: const Text("Générer Bon de Commande"), // النص الجديد بالفرنسية
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5), // اللون الأزرق
                      foregroundColor: Colors.white,
                      // **[تعديل: تصغير حجم الزر]**
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // تم تصغير الحجم العمودي
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 2,
                    ),
                  ),

                  // ❌ تم حذف زر الإضافة الأصلي (الأخضر) هنا

                ],
              ),
            ),
          ),
        ),
        // ------------------------------------------------------------------

        backgroundColor: const Color(0xFFF0F2F5),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10), // Espace après l'AppBar

              // 2. بطاقات الإحصائيات (Stats Cards)
              _buildStatsRow(),
              const SizedBox(height: 24),

              // 3. قسم المخطط البياني (Chart & Quick Data)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildSalesChartCard()),
                  const SizedBox(width: 20),
                  Expanded(flex: 1, child: _buildQuickActionsCard()),
                ],
              ),
              const SizedBox(height: 30),

              // 4. جدول الطلبات (Sales Orders Table)
              _buildSalesTable(),
            ],
          ),
        ),
      ),
    );
  }

  // --- عناصر الواجهة (Widgets) ---

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard("Revenu total (Mois)", "152,400 DA", "+10% par rapport au mois dernier", Icons.monetization_on, Colors.green),
        const SizedBox(width: 15),
        _buildStatCard("Commandes en attente", "12 commandes", "5 commandes à réviser", Icons.pending_actions, Colors.orange),
        const SizedBox(width: 15),
        _buildStatCard("Nouveaux clients", "35 clients", "+5 clients cette semaine", Icons.person_add_alt_1, Colors.blue),
        const SizedBox(width: 15),
        _buildStatCard("Taux de conversion", "82%", "Objectif : 85%", Icons.trending_up, Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 28),
                ),
                Text(title, style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 15),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            Text(subtitle, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Évolution Mensuelle des Ventes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: Text(
                "Ici apparaîtra le graphique linéaire (LineChart) de l'évolution des revenus\n(Exemple : 6 derniers mois)",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400, fontStyle: FontStyle.italic, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Actions Rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          _buildQuickActionItem(Icons.receipt_long, "Afficher les factures", Colors.blueGrey),
          _buildQuickActionItem(Icons.list_alt, "Préparer les commandes", Colors.orange),
          _buildQuickActionItem(Icons.local_shipping, "Planifier les livraisons", Colors.cyan),
          _buildQuickActionItem(Icons.analytics, "Rapport de performance", Colors.purple),
          _buildQuickActionItem(Icons.email, "Envoyer une facture", Colors.teal),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(IconData icon, String title, Color color) {
    // تم تغيير اتجاه الـ Row إلى LTR ليناسب اللغة الفرنسية
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start, // تم تغيير المحاذاة إلى Start ليناسب LTR
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSalesTable() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Dernières Commandes de Vente", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          // هذا هو مكان جدول البيانات الفعلي
          const Center(
            child: Text(
              "Tableau détaillé des dernières commandes de vente\n(Incluant Client, Montant, Date, Statut)",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}