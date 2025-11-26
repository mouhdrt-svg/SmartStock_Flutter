// lib/cote/products_page.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
// ⚠️ تأكد من صحة مسار هذا الملف
import 'add_product_page.dart';

// -------------------------------------------------------------------------
// 1. نموذج بيانات المنتج
// -------------------------------------------------------------------------

class Product {
  final String imagePath;
  final String reference;
  final String name;
  final String code;
  final String type; // 'Intense' أو 'Vente'
  final double quantity;
  final double price;

  Product({
    required this.imagePath,
    required this.reference,
    required this.name,
    required this.code,
    required this.type,
    required this.quantity,
    required this.price,
  });
}

// -------------------------------------------------------------------------
// 2. قائمة المنتجات التجريبية (تمت الترجمة)
// -------------------------------------------------------------------------

final List<Product> _products = [
  Product(imagePath: 'assets/motor.png', reference: 'MOT001', name: 'Moteur d\'aspiration', code: '000354865', type: 'Intense', quantity: 33.00, price: 1500.00),
  Product(imagePath: 'assets/contactor.png', reference: 'CON045', name: 'Contacteur pour tableau électrique', code: '000748956', type: 'Intense', quantity: 13.00, price: 550.00),
  Product(imagePath: 'assets/courroie.png', reference: 'COU987', name: 'Courroie RS PRO', code: '000426789', type: 'Intense', quantity: 20.00, price: 80.00),
  Product(imagePath: 'assets/equipement.png', reference: 'AAC099', name: 'Flexible pour aspirateur central', code: '00025789', type: 'Intense', quantity: 2.00, price: 950.00),
  Product(imagePath: 'assets/cement_vicate.png', reference: '28190159', name: 'Ciment Vicat', code: '456741852', type: 'Vente', quantity: -11.00, price: 650.00),
  Product(imagePath: 'assets/cement_vicate.png', reference: 'VICAT-CIJ', name: 'Ciment Naturel Vicat', code: '458963223', type: 'Vente', quantity: 0.00, price: 700.00),
  Product(imagePath: 'assets/cement_gris.png', reference: 'CEM-BLL', name: 'Ciment Gris Vicat', code: '458685219', type: 'Vente', quantity: 14.00, price: 620.00),
  Product(imagePath: 'assets/cement_naturel.png', reference: '53120872', name: 'Ciment Naturel', code: '456962147', type: 'Vente', quantity: 20.00, price: 750.00),
];


// ---   ✅   الصفحة 1: المنتجات (تم تصحيح الأخطاء) ---
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 🎨 تعريف الألوان الجديدة (مستوحاة من تصميم SmartStock الداكن)
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color primaryTextColor = Colors.white;
    // لون الواجهة لوحدة المنتجات: أخضر/أزرق
    const Color productsAccentColor = Color(0xFF4CAF50);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // تم ترجمة العنوان
                const Text(
                  "Produits",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 250,
                  child: TextField(
                    // تم تعديل محاذاة النص ليتناسب مع الفرنسية
                    textAlign: TextAlign.left,
                    decoration: InputDecoration(
                      // تم ترجمة hintText
                      hintText: "Rechercher un produit...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search, size: 20, color: productsAccentColor),
                      filled: true,
                      fillColor: cardBackgroundColor,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Colors.white24)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Colors.white24)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: productsAccentColor, width: 2)),
                    ),
                    style: const TextStyle(color: primaryTextColor),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddProductPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18, color: Colors.black),
                  // تم ترجمة الزر
                  label: const Text("Ajouter un produit", style: TextStyle(color: Colors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: productsAccentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _buildDonutCard(
                  // تم ترجمة العنوان
                  title: "Classification des Produits",
                  sections: [
                    PieChartSectionData(value: 40, color: Colors.blue, showTitle: false, radius: 25),
                    PieChartSectionData(value: 30, color: Colors.green, showTitle: false, radius: 25),
                    PieChartSectionData(value: 20, color: Colors.orange, showTitle: false, radius: 25),
                    PieChartSectionData(value: 10, color: Colors.red, showTitle: false, radius: 25),
                  ],
                  // تم ترجمة المفاتيح
                  legends: {
                    "Électronique": Colors.blue,
                    "Outils": Colors.green,
                    "Matériaux de construction": Colors.orange,
                    "Pièces détachées": Colors.red,
                  },
                  accentColor: productsAccentColor,
                ),
                const SizedBox(width: 20),
                _buildDonutCard(
                  // تم ترجمة العنوان
                  title: "Statut du Stock",
                  sections: [
                    PieChartSectionData(value: 60, color: Colors.green, showTitle: false, radius: 25),
                    PieChartSectionData(value: 25, color: Colors.orange, showTitle: false, radius: 25),
                    PieChartSectionData(value: 15, color: Colors.red, showTitle: false, radius: 25),
                  ],
                  // تم ترجمة المفاتيح
                  legends: {
                    "Disponible": Colors.green,
                    "Stock faible": Colors.orange,
                    "Épuisé": Colors.red,
                  },
                  accentColor: productsAccentColor,
                ),
                const SizedBox(width: 20),
                _buildDonutCard(
                  // تم ترجمة العنوان
                  title: "Produits par Fournisseur",
                  sections: [
                    PieChartSectionData(value: 50, color: Colors.purple, showTitle: false, radius: 25),
                    PieChartSectionData(value: 35, color: Colors.teal, showTitle: false, radius: 25),
                    PieChartSectionData(value: 15, color: Colors.cyan, showTitle: false, radius: 25),
                  ],
                  // تم ترجمة المفاتيح
                  legends: {
                    "Fournisseur A": Colors.purple,
                    "Fournisseur B": Colors.teal,
                    "Fournisseur C": Colors.cyan,
                  },
                  accentColor: productsAccentColor,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // 🔄 استدعاء دالة الجدول مع تمرير context
            _buildProductDataTable(context, productsAccentColor, cardBackgroundColor),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // 3. دالة بناء جدول المنتجات الرئيسي
  // -------------------------------------------------------------------------

  Widget _buildProductDataTable(BuildContext context, Color accentColor, Color cardColor) {
    // المحتوى هنا لا يحتوي على نصوص عربية مباشرة
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];
          // ⬅️ تمرير context إلى دالة بناء الصف
          return _buildProductRow(context, product, accentColor);
        },
      ),
    );
  }

  // -------------------------------------------------------------------------
  // 4. دالة بناء صف المنتج (Product Row) - تم تصحيح خطأ الـ context هنا
  // -------------------------------------------------------------------------

  Widget _buildProductRow(BuildContext context, Product product, Color accentColor) { // ⬅️ استقبال context
    Color typeColor = product.type == 'Intense' ? const Color(0xFFFFA726) : const Color(0xFF66BB6A);
    Color quantityColor = product.quantity <= 0 ? Colors.red.shade400 : Colors.green.shade400;

    Widget buildActionIcon(IconData icon, Color color) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: () {
            // ✅ تم ترجمة رسالة SnackBar
            String actionName;
            if (icon == Icons.add_circle_outline) {
              actionName = 'Ajout de stock';
            } else if (icon == Icons.remove_circle_outline) {
              actionName = 'Retrait de stock';
            } else if (icon == Icons.edit) {
              actionName = 'Modification';
            } else if (icon == Icons.delete) {
              actionName = 'Suppression';
            } else {
              actionName = 'Action cliquée';
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Action: $actionName pour le produit ${product.reference}', textAlign: TextAlign.left)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. صورة المنتج (Placeholder)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: AssetImage(product.imagePath),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) => const Icon(Icons.inventory_2, color: Colors.white70, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 15),

          // 2. المرجع (Reference)
          Expanded(
            flex: 2,
            child: Text(
              product.reference,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // 3. اسم المنتج (Name)
          Expanded(
            flex: 4,
            child: Text(
              product.name,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // 4. الكود (Code)
          Expanded(
            flex: 2,
            child: Text(
              product.code,
              textAlign: TextAlign.left,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),

          // 5. النوع (Type - Intense / Vente)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              product.type,
              style: TextStyle(color: typeColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(width: 15),

          // 6. الكمية (Quantity)
          Expanded(
            flex: 1,
            child: Text(
              product.quantity.toStringAsFixed(2),
              textAlign: TextAlign.right,
              style: TextStyle(color: quantityColor, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 15),

          // 7. أزرار الأكشن (Actions)
          Row(
            children: [
              buildActionIcon(Icons.add_circle_outline, Colors.green.shade400),
              buildActionIcon(Icons.remove_circle_outline, Colors.orange.shade400),
              buildActionIcon(Icons.edit, accentColor),
              buildActionIcon(Icons.delete, Colors.red.shade400),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------------
// 5. الدوال المساعدة (الرسوم البيانية)
// -------------------------------------------------------------------------

Widget _buildDonutCard({
  required String title,
  required List<PieChartSectionData> sections,
  required Map<String, Color> legends,
  required Color accentColor,
}) {
  const Color cardBackgroundColor = Color(0xFF282C3E);
  const Color primaryTextColor = Colors.white;

  // لا يوجد نصوص عربية مباشرة هنا، فقط استخدام المتغيرات المعرفة مسبقًا بالفرنسية
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryTextColor)),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    borderData: FlBorderData(show: false),
                    centerSpaceRadius: 30,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: legends.entries.map((entry) => _buildLegendItem(entry.key, entry.value)).toList(),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _buildLegendItem(String title, Color color) {
  // لا يوجد نصوص عربية مباشرة هنا
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    ),
  );
}