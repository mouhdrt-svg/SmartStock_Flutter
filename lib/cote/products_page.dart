import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_product_page.dart';

// --- نموذج البيانات (Model) ---
class Product {
  final String docId;
  final String reference;
  final String name;
  final String code;
  final String type;
  final double quantity;
  final double price;

  Product({
    required this.docId,
    required this.reference,
    required this.name,
    required this.code,
    required this.type,
    required this.quantity,
    required this.price,
  });
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color primaryTextColor = Colors.white;
    const Color productsAccentColor = Color(0xFF4CAF50);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان وشريط البحث
            Row(
              children: [
                const Text("Produits", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryTextColor)),
                const Spacer(),
                _buildSearchField(cardBackgroundColor, productsAccentColor),
                const SizedBox(width: 16),
                _buildAddButton(context, productsAccentColor),
              ],
            ),
            const SizedBox(height: 24),

            // قسم الرسوم البيانية (Donut Charts)
            Row(
              children: [
                _buildDonutCard(
                  title: "Statut du Stock",
                  accentColor: productsAccentColor,
                  sections: [
                    PieChartSectionData(value: 60, color: Colors.green, radius: 25, showTitle: false),
                    PieChartSectionData(value: 30, color: Colors.orange, radius: 25, showTitle: false),
                    PieChartSectionData(value: 10, color: Colors.red, radius: 25, showTitle: false),
                  ],
                  legends: {"Disponible": Colors.green, "Stock faible": Colors.orange, "Épuisé": Colors.red},
                ),
                const SizedBox(width: 20),
                _buildDonutCard(
                  title: "Catégories",
                  accentColor: productsAccentColor,
                  sections: [PieChartSectionData(value: 100, color: Colors.blue, radius: 25, showTitle: false)],
                  legends: {"Général": Colors.blue},
                ),
              ],
            ),
            const SizedBox(height: 24),

            // جدول البيانات المرتبط بـ Firebase مباشرة
            _buildLiveProductTable(context, productsAccentColor, cardBackgroundColor),
          ],
        ),
      ),
    );
  }

  // دالة جلب البيانات من Firebase Firestore
  Widget _buildLiveProductTable(BuildContext context, Color accentColor, Color cardColor) {
    return StreamBuilder<QuerySnapshot>(
      // الاتصال بمجموعة 'products' في فايربيس
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Erreur de chargement", style: TextStyle(color: Colors.white)));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.green));

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("Aucun produit trouvé", style: TextStyle(color: Colors.white54)));

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accentColor.withOpacity(0.3)),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              Product product = Product(
                docId: docs[index].id,
                reference: data['reference'] ?? 'REF-UNKNOWN',
                name: data['name'] ?? 'Nom inconnu',
                code: data['code'] ?? '000000',
                type: data['type'] ?? 'Vente',
                quantity: (data['quantity'] ?? 0).toDouble(),
                price: (data['price'] ?? 0).toDouble(),
              );
              return _buildProductRow(context, product, accentColor);
            },
          ),
        );
      },
    );
  }

  Widget _buildProductRow(BuildContext context, Product product, Color accentColor) {
    Color typeColor = product.type == 'Intense' ? Colors.orange : Colors.green;
    Color quantityColor = product.quantity < 5 ? Colors.red : Colors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        children: [
          const Icon(Icons.inventory_2, color: Colors.white54, size: 24),
          const SizedBox(width: 15),
          Expanded(flex: 2, child: Text(product.reference, style: const TextStyle(color: Colors.white, fontSize: 14))),
          Expanded(flex: 4, child: Text(product.name, style: const TextStyle(color: Colors.white70, fontSize: 14))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: typeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: Text(product.type, style: TextStyle(color: typeColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 15),

          // تعديل الكمية يدوياً بالضغط عليها
          Expanded(
            child: InkWell(
              onTap: () => _showEditQuantityDialog(context, product),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white10),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  product.quantity.toStringAsFixed(0),
                  textAlign: TextAlign.right,
                  style: TextStyle(color: quantityColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // أزرار التحكم السريع (زيادة، نقصان، حذف) مباشرة في Firebase
          Row(
            children: [
              _actionIcon(Icons.add_circle_outline, Colors.green, () {
                FirebaseFirestore.instance.collection('products').doc(product.docId).update({'quantity': FieldValue.increment(1)});
              }),
              _actionIcon(Icons.remove_circle_outline, Colors.orange, () {
                FirebaseFirestore.instance.collection('products').doc(product.docId).update({'quantity': FieldValue.increment(-1)});
              }),
              _actionIcon(Icons.delete_outline, Colors.red, () {
                _showDeleteDialog(context, product.docId);
              }),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditQuantityDialog(BuildContext context, Product product) {
    TextEditingController controller = TextEditingController(text: product.quantity.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF282C3E),
        title: Text("Modifier la quantité (${product.name})", style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: "Nouvelle quantité",
            labelStyle: TextStyle(color: Colors.green),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.green)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              double? newQty = double.tryParse(controller.text);
              if (newQty != null) {
                FirebaseFirestore.instance.collection('products').doc(product.docId).update({'quantity': newQty});
              }
              Navigator.pop(context);
            },
            child: const Text("Valider", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  // --- دوال بناء الواجهة المساعدة ---

  Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(6.0), child: Icon(icon, color: color, size: 22)));
  }

  Widget _buildDonutCard({required String title, required List<PieChartSectionData> sections, required Map<String, Color> legends, required Color accentColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF282C3E), borderRadius: BorderRadius.circular(16), border: Border.all(color: accentColor.withOpacity(0.3))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(width: 80, height: 80, child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 25, sectionsSpace: 2))),
                const SizedBox(width: 15),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: legends.entries.map((e) => _buildLegendItem(e.key, e.value)).toList()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 2.0), child: Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 11, color: Colors.white70))]));
  }

  Widget _buildSearchField(Color cardColor, Color accentColor) {
    return SizedBox(width: 250, child: TextField(style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: "Rechercher...", hintStyle: const TextStyle(color: Colors.white54, fontSize: 14), prefixIcon: Icon(Icons.search, color: accentColor, size: 20), filled: true, fillColor: cardColor, isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none))));
  }

  Widget _buildAddButton(BuildContext context, Color accentColor) {
    return ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductPage())), icon: const Icon(Icons.add, color: Colors.black, size: 18), label: const Text("Ajouter", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: accentColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)));
  }

  void _showDeleteDialog(BuildContext context, String docId) {
    showDialog(context: context, builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF282C3E),
        title: const Text("Supprimer", style: TextStyle(color: Colors.white)),
        content: const Text("Voulez-vous vraiment supprimer ce produit ?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler", style: TextStyle(color: Colors.white54))),
          TextButton(onPressed: () { FirebaseFirestore.instance.collection('products').doc(docId).delete(); Navigator.pop(context); }, child: const Text("Supprimer", style: TextStyle(color: Colors.red)))
        ]
    ));
  }
}