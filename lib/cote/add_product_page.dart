import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ الاستيراد الصحيح لفايربيس

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  // المتحكمات في النصوص
  final TextEditingController nameController = TextEditingController();
  final TextEditingController refController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  String selectedType = 'Vente';
  bool isLoading = false; // لحالة التحميل أثناء الحفظ

  // ✅ الدالة الجديدة للحفظ مباشرة في Firebase Firestore
  Future<void> saveProductToFirebase() async {
    // التحقق من الحقول الإلزامية
    if (nameController.text.isEmpty || qtyController.text.isEmpty || priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir les champs obligatoires")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // تجهيز البيانات لإرسالها لفايربيس
      final Map<String, dynamic> productData = {
        "name": nameController.text,
        "reference": refController.text.isEmpty ? "REF-${DateTime.now().millisecondsSinceEpoch}" : refController.text,
        "code": codeController.text,
        "quantity": double.tryParse(qtyController.text) ?? 0.0,
        "price": double.tryParse(priceController.text) ?? 0.0,
        "type": selectedType,
        "created_at": FieldValue.serverTimestamp(), // توظيف وقت السيرفر
      };

      // الحفظ في مجموعة 'products'
      await FirebaseFirestore.instance.collection('products').add(productData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Produit enregistré avec succès dans Firebase !"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // العودة لصفحة المنتجات
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur Firebase: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color darkBg = Color(0xFF1E2130);
    const Color cardBg = Color(0xFF282C3E);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text("Ajouter un nouveau produit", style: TextStyle(color: Colors.white)),
        backgroundColor: cardBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInput(nameController, "Nom du produit", Icons.shopping_bag),
            const SizedBox(height: 15),
            _buildInput(refController, "Référence", Icons.tag),
            const SizedBox(height: 15),
            _buildInput(codeController, "Code à barres", Icons.qr_code),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: _buildInput(qtyController, "Quantité", Icons.numbers, isNumber: true)),
                const SizedBox(width: 10),
                Expanded(child: _buildInput(priceController, "Prix (DA)", Icons.attach_money, isNumber: true)),
              ],
            ),
            const SizedBox(height: 20),

            // قائمة اختيار النوع
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white10),
              ),
              child: DropdownButton<String>(
                value: selectedType,
                dropdownColor: cardBg,
                isExpanded: true,
                style: const TextStyle(color: Colors.white),
                underline: const SizedBox(),
                items: ['Vente', 'Intense'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (val) => setState(() => selectedType = val!),
              ),
            ),
            const SizedBox(height: 30),

            // زر الحفظ
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveProductToFirebase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                  "Enregistrer dans Cloud Firestore",
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
        filled: true,
        fillColor: const Color(0xFF282C3E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white10),
        ),
      ),
    );
  }
}