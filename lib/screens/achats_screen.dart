import 'package:flutter/material.dart';
// 🛑 إضافة استيراد للملف الجديد الذي يحوي النافذة المنبثقة
import '../modals//new_purchase_order_dialog.dart'; // تأكد من صحة المسار

// ========================================================================
//  🛒  الصفحة 3: المشتريات وإدارة الطلبات (Achats Screen)
// ========================================================================
class AchatsScreen extends StatelessWidget {
  const AchatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Achats et Gestion des Commandes", // ترجمة: المشتريات وإدارة الطلبات
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPurchasesHeader(context),
            const SizedBox(height: 24),

            // صف بطاقات الملخصات والإحصائيات
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _SummaryCard(
                  title: "Total des Achats (Mois)", // ترجمة: إجمالي المشتريات (الشهر)
                  value: "185,400 DA", // ترجمة: 185,400 دج
                  icon: Icons.shopping_cart_outlined,
                  color: Color(0xFF4CAF50),
                  subtitle: "+10% par rapport au mois dernier", // ترجمة: +10% عن الشهر الماضي
                  isPositive: true,
                )),
                SizedBox(width: 20),
                Expanded(child: _SummaryCard(
                  title: "Demandes d'Approvisionnement en Attente", // ترجمة: طلبات الموافقات المعلقة
                  value: "3 Demandes", // ترجمة: 3 طلبات
                  icon: Icons.assignment_turned_in_outlined,
                  color: Color(0xFF1E88E5),
                  subtitle: "Nécessite une Révision", // ترجمة: تحتاج إلى مراجعة
                  isPositive: false,
                )),
                SizedBox(width: 20),
                Expanded(child: _SummaryCard(
                  title: "Montants Dus", // ترجمة: المبالغ المستحقة
                  value: "45,000 DA", // ترجمة: 45,000 دج
                  icon: Icons.payment_outlined,
                  color: Color(0xFFE53935),
                  subtitle: "Dues dans 7 jours", // ترجمة: مستحقة في 7 أيام
                  isPositive: false,
                )),
                SizedBox(width: 20),
                Expanded(child: _SummaryCard(
                  title: "Responsable des Achats", // ترجمة: المسؤول عن المشتريات
                  value: "Ahmed Ben Ali", // ترجمة: أحمد بن علي
                  icon: Icons.person_pin_circle_outlined,
                  color: Color(0xFFF9A825),
                  subtitle: "Veuillez le Contacter", // ترجمة: الرجاء التواصل معه
                  isPositive: true,
                )),
              ],
            ),
            const SizedBox(height: 30),

            // جدول طلبات الشراء الأخيرة
            _buildRecentPurchasesTable(),
          ],
        ),
      ),
    );
  }

  // بناء رأس الصفحة (العنوان والزر)
  Widget _buildPurchasesHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Bienvenue dans l'unité d'Achats", // ترجمة: مرحباً بك في وحدة المشتريات
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Tableau de Bord Principal des Achats", // ترجمة: لوحة التحكم الرئيسية للمشتريات
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            ElevatedButton.icon(
              onPressed: () {
                // 🛑 استدعاء الكلاس من الملف الجديد 🛑
                showDialog(
                  context: context,
                  builder: (context) => const NewPurchaseOrderDialog(),
                );
              },
              icon: const Icon(Icons.add_shopping_cart, size: 20),
              label: const Text("Ajouter une Nouvelle Commande d'Achat"), // ترجمة: إضافة طلب شراء جديد
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D1B2A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // بناء جدول طلبات الشراء الأخيرة
  Widget _buildRecentPurchasesTable() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Dernières Commandes d'Achat", // ترجمة: طلبات الشراء الأخيرة
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              // مربع بحث مبسط
              SizedBox(
                width: 250,
                child: TextField(
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: "Rechercher par Fournisseur/N°...", // ترجمة: بحث حسب المورد/الرقم...
                    prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: DataTable(
              columnSpacing: 30,
              dataRowHeight: 55,
              headingRowColor: MaterialStateProperty.resolveWith((states) => Colors.grey.shade100),
              columns: const [
                DataColumn(label: Text("N° Commande", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: رقم الطلب
                DataColumn(label: Text("Date", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: التاريخ
                DataColumn(label: Text("Fournisseur", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: المورد
                DataColumn(label: Text("Valeur", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: القيمة
                DataColumn(label: Text("Statut", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: الحالة
                DataColumn(label: Text("Responsable", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: المسؤول
                DataColumn(label: Text("Action", style: TextStyle(fontWeight: FontWeight.bold))), // ترجمة: الإجراء
              ],
              rows: _buildMockPurchaseRows(),
            ),
          ),
        ],
      ),
    );
  }

  // بناء صفوف وهمية للجدول
  List<DataRow> _buildMockPurchaseRows() {
    final List<Map<String, dynamic>> data = [
      {"id": "PO-1025", "date": "01/11/2025", "supplier": "Fournisseur A", "value": "12,500 DA", "status": "Payée", "manager": "Ahmed"}, // ترجمة: مورد أ، تم الدفع، أحمد
      {"id": "PO-1024", "date": "29/10/2025", "supplier": "Fournisseur B", "value": "8,900 DA", "status": "En Attente", "manager": "Fatima"}, // ترجمة: مورد ب، معلق، فاطمة
      {"id": "PO-1023", "date": "25/10/2025", "supplier": "Fournisseur C", "value": "35,100 DA", "status": "Due", "manager": "Ahmed"}, // ترجمة: مورد ج، مستحق، أحمد
      {"id": "PO-1022", "date": "20/10/2025", "supplier": "Fournisseur A", "value": "15,000 DA", "status": "Payée", "manager": "Fatima"}, // ترجمة: مورد أ، تم الدفع، فاطمة
    ];

    return data.map((item) {
      Color statusColor = Colors.grey;
      if (item['status'] == 'Payée') {
        statusColor = Colors.green.shade700;
      } else if (item['status'] == 'En Attente') {
        statusColor = Colors.orange.shade700;
      } else if (item['status'] == 'Due') {
        statusColor = Colors.red.shade700;
      }

      return DataRow(
        cells: [
          // 1. رقم الطلب
          DataCell(
            Text(item['id']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          // 2. التاريخ
          DataCell(
            Text(item['date']!),
          ),
          // 3. المورد
          DataCell(
            Text(item['supplier']!),
          ),
          // 4. القيمة
          DataCell(
            Text(item['value']!, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          // 5. الحالة
          DataCell(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                item['status']!,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          // 6. المسؤول
          DataCell(
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(item['manager']!, style: const TextStyle(color: Colors.black87)),
                const SizedBox(width: 8),
                const Icon(Icons.account_circle, size: 20, color: Colors.blueGrey),
              ],
            ),
          ),
          // 7. الإجراء
          DataCell(
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.black54),
              onSelected: (value) {
                // تنفيذ الإجراء
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'view', child: Text('Voir les Détails')), // ترجمة: عرض التفاصيل
                const PopupMenuItem(value: 'edit', child: Text('Modifier la Commande')), // ترجمة: تعديل الطلب
                const PopupMenuItem(value: 'invoice', child: Text('Émettre une Facture')), // ترجمة: إصدار فاتورة
              ],
            ),
          ),
        ].toList(),
      );
    }).toList();
  }
}

// بطاقة ملخص صغيرة
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;
  final bool isPositive;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle = '',
    this.isPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    Color subColor = isPositive ? Colors.green.shade600 : Colors.red.shade600;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 24),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.black54, fontSize: 14),
                textAlign: TextAlign.right,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          const SizedBox(height: 8),
          // عرض Subtitle الجديد
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: subColor),
            ),
        ].reversed.toList(),
      ),
    );
  }
}