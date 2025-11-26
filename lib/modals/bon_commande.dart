import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ========================================================================
//  Dialogue لعرض نموذج "Bon de Commande" على شكل وثيقة
// ========================================================================
class NewCommandeDialog extends StatefulWidget {
  const NewCommandeDialog({super.key});

  @override
  State<NewCommandeDialog> createState() => _NewCommandeDialogState();
}

// نموذج لبيانات سطر المنتج في الطلب
class CommandeItem {
  String product;
  int quantity;
  double unitPrice;

  CommandeItem({required this.product, this.quantity = 1, required this.unitPrice});

  // حساب المجموع الفرعي
  double get total => quantity * unitPrice;
}

class _NewCommandeDialogState extends State<NewCommandeDialog> {
  // متغيرات لحفظ حالة الحقول
  String? _selectedClient;
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7)); // تاريخ تسليم افتراضي
  String _reference = 'CMMD-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

  // قائمة وهمية للعملاء والمنتجات
  final List<String> clients = ['Client A (SARL)', 'Client B (EURL)', 'Client C (SPRL)'];
  final Map<String, double> productsMap = {
    'Produit X': 100.0,
    'Produit Y': 50.0,
    'Produit Z': 200.0,
    'Service Alpha': 350.0,
  };

  // قائمة العناصر المطلوبة (بها عنصر افتراضي)
  List<CommandeItem> _items = [
    CommandeItem(product: 'Produit X', unitPrice: 100.0, quantity: 2),
  ];

  // دالة لحساب المجموع الكلي للطلب
  double get _totalAmount {
    return _items.fold(0.0, (sum, item) => sum + item.total);
  }

  // دالة لاختيار تاريخ التسليم
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _deliveryDate) {
      setState(() {
        _deliveryDate = picked;
      });
    }
  }

  // دالة لإضافة سطر منتج جديد
  void _addItem() {
    setState(() {
      // إضافة عنصر جديد بمنتج افتراضي وقيمة افتراضية
      _items.add(CommandeItem(product: productsMap.keys.first, unitPrice: productsMap.values.first));
    });
  }

  // دالة لحذف سطر منتج
  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  // دالة لتحديث المنتج في سطر معين
  void _updateItemProduct(int index, String? newProduct) {
    if (newProduct != null && productsMap.containsKey(newProduct)) {
      setState(() {
        _items[index].product = newProduct;
        _items[index].unitPrice = productsMap[newProduct]!;
      });
    }
  }

  // دالة لتحديث الكمية في سطر معين
  void _updateItemQuantity(int index, String value) {
    final int? quantity = int.tryParse(value);
    if (quantity != null && quantity > 0) {
      setState(() {
        _items[index].quantity = quantity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ الحل النهائي: نستخدم Localizations.override لفرض الاتجاه LTR
    return Localizations.override(
      context: context,
      locale: const Locale('en', 'US'), // استخدام locale يعتمد على LTR
      child: Builder(
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            titlePadding: const EdgeInsets.all(0),
            contentPadding: const EdgeInsets.all(30),

            // استخدام SizedBox مع عرض كبير ومحدد ليظهر كوثيقة
            content: SizedBox(
              width: 800, // زيادة العرض ليتسع للوثيقة
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =======================================================
                      // 1. العنوان وتفاصيل الوثيقة (Header)
                      // =======================================================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // شعار الشركة ومعلوماتها
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Votre Entreprise", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E88E5))),
                              Text("Adresse, Ville, Pays", style: TextStyle(color: Colors.grey.shade600)),
                              Text("NIF: 1234567890", style: TextStyle(color: Colors.grey.shade600)),
                            ],
                          ),

                          // عنوان الوثيقة ورقمها
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("BON DE COMMANDE", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(5)),
                                child: Text(_reference, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF4CAF50))),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 30, color: Colors.black54),

                      // =======================================================
                      // 2. معلومات العميل وتواريخ الطلب
                      // =======================================================
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // معلومات العميل
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Client:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  decoration: _inputDecoration("Sélectionner un Client"),
                                  items: clients.map((String client) {
                                    return DropdownMenuItem<String>(
                                      value: client,
                                      child: Text(client),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      _selectedClient = newValue;
                                    });
                                  },
                                  value: _selectedClient,
                                  hint: const Text("Choisir un client"),
                                ),
                                // يمكنك إضافة حقول أخرى مثل عنوان العميل هنا
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),
                          // التواريخ
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoField("Date de Commande", DateFormat('dd/MM/yyyy').format(DateTime.now())),
                                const SizedBox(height: 15),
                                _buildDateField(context),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // =======================================================
                      // 3. جدول تفاصيل الطلب (Items Table)
                      // =======================================================
                      const Text("Détails des Produits Commandés", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 15),

                      _buildItemsTable(),
                      const SizedBox(height: 15),

                      // زر إضافة سطر جديد للمنتج
                      TextButton.icon(
                        onPressed: _addItem,
                        icon: const Icon(Icons.add, color: Color(0xFF1E88E5)),
                        label: const Text("Ajouter une ligne de produit", style: TextStyle(color: Color(0xFF1E88E5), fontWeight: FontWeight.w600)),
                      ),

                      const SizedBox(height: 30),

                      // =======================================================
                      // 4. المجموع الكلي (Total Summary)
                      // =======================================================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 300,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              children: [
                                _buildTotalRow("Total HT (Hors Taxes)", _totalAmount),
                                const Divider(height: 15),
                                _buildTotalRow("TVA (19%)", _totalAmount * 0.19),
                                const Divider(height: 20, thickness: 2, color: Color(0xFF1A202C)),
                                _buildTotalRow("NET À PAYER (TTC)", _totalAmount * 1.19, isBold: true, fontSize: 16),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // 5. ملاحظات (Notes)
                      TextFormField(
                        decoration: _inputDecoration("Notes Spéciales / Conditions de Paiement"),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: <Widget>[
              // زر إلغاء
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Annuler / Fermer", style: TextStyle(color: Colors.red)),
              ),
              // زر حفظ وإضافة الطلب
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Logic d'enregistrement du bon de commande
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text("Enregistrer le Bon de Commande"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // =======================================================
  //  Widgets المساعدة
  // =======================================================

  // تنسيق حقول الإدخال
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      fillColor: Colors.grey.shade50,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      isDense: true,
    );
  }

  // حقل عرض معلومات الطلب (غير قابل للتعديل)
  Widget _buildInfoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  // حقل تاريخ التسليم
  Widget _buildDateField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Date de Livraison Estimée", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  DateFormat('dd/MM/yyyy').format(_deliveryDate),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => _selectDate(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              ),
              child: const Icon(Icons.edit_calendar, size: 20),
            ),
          ],
        ),
      ],
    );
  }

  // جدول تفاصيل المنتجات
  Widget _buildItemsTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(4), // Produit
        1: FlexColumnWidth(1.5), // Quantité
        2: FlexColumnWidth(2), // Prix Unitaire
        3: FlexColumnWidth(2.5), // Total
        4: FixedColumnWidth(50), // Action
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder.all(color: Colors.grey.shade300, width: 1, borderRadius: BorderRadius.circular(8)),
      children: [
        // صف العنوان
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade100),
          children: [
            _buildTableCell("Produit", isHeader: true),
            _buildTableCell("Qté", isHeader: true),
            _buildTableCell("Prix Unitaire (DA)", isHeader: true),
            _buildTableCell("Total (DA)", isHeader: true),
            _buildTableCell("Action", isHeader: true),
          ],
        ),
        // صفوف المنتجات
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          CommandeItem item = entry.value;

          return TableRow(
            children: [
              // 1. المنتج (Dropdown)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: item.product,
                    items: productsMap.keys.map((String product) {
                      return DropdownMenuItem<String>(
                        value: product,
                        child: Text(product, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (String? newValue) => _updateItemProduct(index, newValue),
                  ),
                ),
              ),
              // 2. الكمية (TextField)
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: TextFormField(
                  initialValue: item.quantity.toString(),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(8)),
                  onChanged: (value) => _updateItemQuantity(index, value),
                ),
              ),
              // 3. سعر الوحدة
              _buildTableCell(NumberFormat.currency(locale: 'fr_DZ', symbol: '').format(item.unitPrice), isData: true),
              // 4. المجموع الفرعي
              _buildTableCell(NumberFormat.currency(locale: 'fr_DZ', symbol: '').format(item.total), isData: true),
              // 5. زر الحذف
              Center(
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeItem(index),
                ),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  // خلايا الجدول
  Widget _buildTableCell(String text, {bool isHeader = false, bool isData = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        textAlign: isHeader || isData ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontWeight: isHeader ? FontWeight.bold : isData ? FontWeight.w600 : FontWeight.normal,
          color: isHeader ? Colors.black87 : Colors.black,
          fontSize: isHeader ? 14 : 15,
        ),
      ),
    );
  }

  // صف المجموع في الأسفل
  Widget _buildTotalRow(String label, double amount, {bool isBold = false, double fontSize = 16}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              fontSize: fontSize,
              color: isBold ? const Color(0xFF1A202C) : Colors.black87,
            ),
          ),
          Text(
            NumberFormat.currency(locale: 'fr_DZ', symbol: ' DA').format(amount),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.normal,
              fontSize: fontSize,
              color: isBold ? const Color(0xFF4CAF50) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}