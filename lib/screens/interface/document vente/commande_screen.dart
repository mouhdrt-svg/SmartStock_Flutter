import 'package:flutter/material.dart';

class CommandeScreen extends StatefulWidget {
  const CommandeScreen({super.key});

  @override
  State<CommandeScreen> createState() => _CommandeScreenState();
}

class _CommandeScreenState extends State<CommandeScreen> {
  // بيانات الشركة (Expéditeur) - قابلة للتعديل
  String companyName = "VOTRE ENTREPRISE";
  String companyInfo = "Cité des Affaires, Alger\nTél: 021 XX XX XX\nNIF: 000123456789";

  // بيانات الطلبية (Commande)
  String cmdNumber = "BC-2026/054";
  String dateCmd = "09/01/2026";
  String paymentMethod = "Virement Bancaire";
  String deliveryTime = "15 Jours";

  List<Map<String, dynamic>> items = [
    {"desc": "Désignation Produit", "qty": 1, "price": 0.0},
  ];

  double get totalHT => items.fold(0, (sum, item) => sum + (item['qty'] * item['price']));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      appBar: AppBar(
        title: const Text("Édition Bon de Commande", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade900,
        elevation: 1,
        actions: [
          _buildTopButton(Icons.save, "Sauvegarder", Colors.blue.shade800),
          _buildTopButton(Icons.download, "Exporter PDF", Colors.green.shade700),
          const SizedBox(width: 15),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Center(
          child: Container(
            width: 850, // مقاس A4 تقريباً
            padding: const EdgeInsets.all(50),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const Divider(height: 50, thickness: 1.5),
                _buildDetailsAndClient(),
                const SizedBox(height: 40),
                _buildItemsTable(),
                _buildAddButton(),
                const Divider(height: 50),
                _buildTotalsAndConditions(),
                const SizedBox(height: 50),
                _buildSignatures(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // رأس الصفحة (Header)
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("BON DE COMMANDE", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
            const SizedBox(height: 10),
            _editableSmallField("N° BC: ", cmdNumber, (v) => cmdNumber = v),
            _editableSmallField("Date: ", dateCmd, (v) => dateCmd = v),
          ],
        ),
        // شعار الشركة القابل للتعديل نصياً
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(color: Colors.blue.shade900, width: 2)),
          child: const Icon(Icons.description_outlined, size: 50, color: Color(0xFF0D47A1)),
        )
      ],
    );
  }

  // معلومات الزبون وشروط الدفع
  Widget _buildDetailsAndClient() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _infoBox("DE (Fournisseur)", companyName, true, companyInfo, (v) => companyName = v, (v) => companyInfo = v),
        _infoBox("À (Client)", "NOM DU CLIENT", true, "Adresse du client\nTél: 0XX XX XX XX\nNIF: XXXXXXXXXXX", (v) {}, (v) {}),
      ],
    );
  }

  // جدول السلع
  Widget _buildItemsTable() {
    return Table(
      border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade300)),
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: const Color(0xFF0D47A1).withOpacity(0.05)),
          children: const [
            _CellHead("Désignation des articles"), _CellHead("Qté"), _CellHead("P.U (DA)"), _CellHead("Total HT"),
          ],
        ),
        for (int i = 0; i < items.length; i++)
          TableRow(
            children: [
              _EditCell(items[i]['desc'], (v) => items[i]['desc'] = v),
              _EditCell(items[i]['qty'].toString(), (v) => setState(() => items[i]['qty'] = double.tryParse(v) ?? 0), isNum: true),
              _EditCell(items[i]['price'].toString(), (v) => setState(() => items[i]['price'] = double.tryParse(v) ?? 0), isNum: true),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Text("${(items[i]['qty'] * items[i]['price']).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
      ],
    );
  }

  // قسم المجاميع وشروط البيع
  Widget _buildTotalsAndConditions() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // شروط جزائرية كلاسيكية
        SizedBox(
          width: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("CONDITIONS GÉNÉRALES", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
              const SizedBox(height: 10),
              _editableSmallField("Mode de paiement: ", paymentMethod, (v) => paymentMethod = v),
              _editableSmallField("Délai de livraison: ", deliveryTime, (v) => deliveryTime = v),
              const Text("\nNote: Cette commande est soumise aux conditions de vente en vigueur.", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        // المبالغ
        SizedBox(
          width: 250,
          child: Column(
            children: [
              _totalRow("Total HT", "${totalHT.toStringAsFixed(2)} DA"),
              _totalRow("TVA (19%)", "${(totalHT * 0.19).toStringAsFixed(2)} DA"),
              const Divider(thickness: 1, color: Colors.black),
              _totalRow("TOTAL TTC", "${(totalHT * 1.19).toStringAsFixed(2)} DA", isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  // التواقيع
  Widget _buildSignatures() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _signatureBox("Cachet et Signature Client"),
        _signatureBox("Visa Entreprise (Fournisseur)"),
      ],
    );
  }

  // أدوات مساعدة (Widgets Helpers)
  Widget _infoBox(String title, String name, bool edit, String details, Function(String) onN, Function(String) onD) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1), fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          width: 350,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              TextFormField(initialValue: name, style: const TextStyle(fontWeight: FontWeight.bold), decoration: const InputDecoration(border: InputBorder.none, isDense: true), onChanged: onN),
              const Divider(),
              TextFormField(initialValue: details, maxLines: 3, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(border: InputBorder.none, isDense: true), onChanged: onD),
            ],
          ),
        ),
      ],
    );
  }

  Widget _totalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.bold, fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }

  Widget _signatureBox(String title) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(height: 80, width: 220, decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300))),
      ],
    );
  }

  Widget _editableSmallField(String label, String init, Function(String) onSet) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        SizedBox(width: 150, child: TextFormField(initialValue: init, style: const TextStyle(fontSize: 13), decoration: const InputDecoration(border: InputBorder.none, isDense: true), onChanged: onSet)),
      ],
    );
  }

  Widget _buildTopButton(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: ElevatedButton.icon(onPressed: () {}, icon: Icon(icon, size: 18), label: Text(label), style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white)),
    );
  }

  Widget _buildAddButton() {
    return TextButton.icon(onPressed: () => setState(() => items.add({"desc": "Article...", "qty": 1, "price": 0.0})), icon: const Icon(Icons.add_circle), label: const Text("Ajouter une ligne"));
  }
}

class _EditCell extends StatelessWidget {
  final String val;
  final Function(String) onSet;
  final bool isNum;
  const _EditCell(this.val, this.onSet, {this.isNum = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: TextFormField(initialValue: val, keyboardType: isNum ? TextInputType.number : TextInputType.text, style: const TextStyle(fontSize: 13), decoration: const InputDecoration(border: InputBorder.none), onChanged: onSet),
    );
  }
}

class _CellHead extends StatelessWidget {
  final String t;
  const _CellHead(this.t);
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(15), child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))));
  }
}