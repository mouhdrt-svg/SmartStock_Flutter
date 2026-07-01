import 'package:flutter/material.dart';

class FactureScreen extends StatefulWidget {
  const FactureScreen({super.key});

  @override
  State<FactureScreen> createState() => _FactureScreenState();
}

class _FactureScreenState extends State<FactureScreen> {
  // بيانات الفاتورة القابلة للتعديل
  String invoiceNumber = "2024/001";
  String clientInfo = "Nom du Client: [Modifier]\nAdresse: [Modifier]\nNIF/AI: [Modifier]";

  List<Map<String, dynamic>> items = [
    {"desc": "Ordinateur Portable", "qty": 1, "price": 142000.00},
  ];

  // حساب الإجمالي
  double get totalHT => items.fold(0, (sum, item) => sum + (item['qty'] * item['price']));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text("Mode Édition (Style Word)", style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.blue),
            onPressed: () => _showSnackBar("Modifications enregistrées"),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.green),
            onPressed: () => _showSnackBar("Exportation PDF en cours..."),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        child: Center(
          child: Container(
            width: 850, // عرض ورقة A4
            padding: const EdgeInsets.all(50),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
            ),
            child: Column(
              children: [
                _buildHeader(),
                const Divider(height: 60),
                _buildEditableInfoSection(),
                const SizedBox(height: 40),
                _buildEditableTable(),
                _buildAddRowButton(),
                const Divider(height: 60),
                _buildTotalsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // رأس الفاتورة قابل للتعديل
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("FACTURE N°", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            SizedBox(
              width: 200,
              child: TextFormField(
                initialValue: invoiceNumber,
                style: const TextStyle(fontSize: 20, color: Colors.blueGrey),
                decoration: const InputDecoration(border: InputBorder.none, hintText: "N° Facture"),
                onChanged: (val) => invoiceNumber = val,
              ),
            ),
          ],
        ),
        const Icon(Icons.business_center, size: 60, color: Colors.grey),
      ],
    );
  }

  // قسم معلومات العميل قابل للتعديل
  Widget _buildEditableInfoSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _infoBox("ÉMETTEUR", "SARL EL AMEL IMPORT EXPORT\nAlger, Algérie", editable: false),
        _infoBox("CLIENT", clientInfo, editable: true, onChanged: (val) => clientInfo = val),
      ],
    );
  }

  Widget _infoBox(String title, String content, {required bool editable, Function(String)? onChanged}) {
    return SizedBox(
      width: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
          const SizedBox(height: 10),
          editable
              ? TextFormField(
            initialValue: content,
            maxLines: 4,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(fillColor: Colors.blue.withOpacity(0.05), filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(5))),
            onChanged: onChanged,
          )
              : Text(content, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }

  // جدول احترافي قابل للتعديل بالكامل
  Widget _buildEditableTable() {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      columnWidths: const {0: FlexColumnWidth(4), 1: FlexColumnWidth(1), 2: FlexColumnWidth(2), 3: FlexColumnWidth(2)},
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade100),
          children: const [
            _CellHeader("Désignation"), _CellHeader("Qté"), _CellHeader("Prix (DA)"), _CellHeader("Total"),
          ],
        ),
        for (int i = 0; i < items.length; i++)
          TableRow(
            children: [
              _EditableCell(items[i]['desc'], (val) => setState(() => items[i]['desc'] = val)),
              _EditableCell(items[i]['qty'].toString(), (val) => setState(() => items[i]['qty'] = double.tryParse(val) ?? 0), isNumber: true),
              _EditableCell(items[i]['price'].toString(), (val) => setState(() => items[i]['price'] = double.tryParse(val) ?? 0), isNumber: true),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text("${(items[i]['qty'] * items[i]['price']).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildAddRowButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => setState(() => items.add({"desc": "Nouvel article", "qty": 1, "price": 0.0})),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text("Ajouter une ligne"),
      ),
    );
  }

  // قسم المجموع والتوقيع
  Widget _buildTotalsSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          children: [
            Text("Cachet et Signature", style: TextStyle(fontStyle: FontStyle.italic)),
            SizedBox(height: 60),
            Text("_________________"),
          ],
        ),
        SizedBox(
          width: 280,
          child: Column(
            children: [
              _totalRow("TOTAL HT", "${totalHT.toStringAsFixed(2)} DA"),
              _totalRow("TVA (19%)", "${(totalHT * 0.19).toStringAsFixed(2)} DA"),
              const Divider(thickness: 2),
              _totalRow("TOTAL TTC", "${(totalHT * 1.19).toStringAsFixed(2)} DA", isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _totalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 18 : 14)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 18 : 14)),
        ],
      ),
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }
}

// عناصر الخلية القابلة للتعديل
class _EditableCell extends StatelessWidget {
  final String value;
  final Function(String) onChanged;
  final bool isNumber;
  const _EditableCell(this.value, this.onChanged, {this.isNumber = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: TextFormField(
        initialValue: value,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(8)),
        onChanged: onChanged,
      ),
    );
  }
}

class _CellHeader extends StatelessWidget {
  final String title;
  const _CellHeader(this.title);
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(12), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)));
  }
}