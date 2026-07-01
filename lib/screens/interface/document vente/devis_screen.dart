import 'package:flutter/material.dart';

class DevisScreen extends StatefulWidget {
  const DevisScreen({super.key});

  @override
  State<DevisScreen> createState() => _DevisScreenState();
}

class _DevisScreenState extends State<DevisScreen> {
  String companyName = "VOTRE ENTREPRISE";
  String devisNumber = "DEV-2026/012";
  String dateDevis = "09/01/2026";
  String validiteOffre = "30 Jours";

  List<Map<String, dynamic>> items = [
    {"desc": "Service ou Produit", "qty": 1, "price": 5000.0},
  ];

  double get totalHT => items.fold(0, (sum, item) => sum + (item['qty'] * item['price']));

  @override
  Widget build(BuildContext context) {
    // جلب عرض الشاشة الحالي
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text("Établir un Devis"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blueGrey.shade900,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            // إذا كانت الشاشة أكبر من 850 (مثل الكمبيوتر) نثبت العرض، وإلا نأخذ عرض الشاشة بالكامل
            width: screenWidth > 900 ? 850 : screenWidth * 0.95,
            margin: const EdgeInsets.symmetric(vertical: 20),
            padding: EdgeInsets.all(screenWidth > 600 ? 40 : 15), // تقليل الحشو في الهواتف
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(screenWidth),
                const SizedBox(height: 20),
                _buildStatusBanner(),
                const SizedBox(height: 30),
                _buildPartiesSection(screenWidth),
                const SizedBox(height: 30),
                // التفاف الجدول بـ Scroll أفقي لمنع التجمد في الهواتف
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: screenWidth > 600 ? null : 600, // حد أدنى للجدول في الهاتف
                    child: _buildItemsTable(),
                  ),
                ),
                _buildAddButton(),
                const Divider(height: 40),
                _buildFooterSection(screenWidth),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double sw) {
    return Wrap( // استخدام Wrap بدلاً من Row لمنع التداخل
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: companyName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo),
                decoration: const InputDecoration(border: InputBorder.none, hintText: "Nom Entreprise"),
                onChanged: (v) => companyName = v,
              ),
              const Text("Service Commercial", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: sw > 600 ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            const Text("DEVIS", style: TextStyle(fontSize: 30, fontWeight: FontWeight.w100)),
            _editableSmallField("N° ", devisNumber, (v) => devisNumber = v),
            _editableSmallField("Date: ", dateDevis, (v) => dateDevis = v),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.05), border: Border(left: BorderSide(color: Colors.indigo.shade700, width: 4))),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: Colors.indigo),
          const SizedBox(width: 8),
          const Text("Validité : ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Expanded(
            child: TextFormField(
              initialValue: validiteOffre,
              style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 13),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true),
              onChanged: (v) => validiteOffre = v,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartiesSection(double sw) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _addressBox("DE (Émetteur)", "Adresse...\nContact: 0XX\nEmail: ...", sw),
        _addressBox("À (Client)", "Nom Client\nAdresse\nTéléphone", sw),
      ],
    );
  }

  Widget _buildItemsTable() {
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {0: FixedColumnWidth(250), 1: FixedColumnWidth(60), 2: FixedColumnWidth(100), 3: FixedColumnWidth(120)},
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade50),
          children: const [_CellHead("Description"), _CellHead("Qté"), _CellHead("Prix (DA)"), _CellHead("Total")],
        ),
        for (int i = 0; i < items.length; i++)
          TableRow(
            children: [
              _EditCell(items[i]['desc'], (v) => items[i]['desc'] = v),
              _EditCell(items[i]['qty'].toString(), (v) => setState(() => items[i]['qty'] = double.tryParse(v) ?? 0), isNum: true),
              _EditCell(items[i]['price'].toString(), (v) => setState(() => items[i]['price'] = double.tryParse(v) ?? 0), isNum: true),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text("${(items[i]['qty'] * items[i]['price']).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildFooterSection(double sw) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 40,
      runSpacing: 20,
      children: [
        const SizedBox(
          width: 300,
          child: Text("Notes: القيمة صالحة لمدة 30 يوم من تاريخ العرض.", style: TextStyle(fontSize: 11, color: Colors.grey)),
        ),
        SizedBox(
          width: 250,
          child: Column(
            children: [
              _totalRow("Total HT", "${totalHT.toStringAsFixed(2)} DA"),
              _totalRow("TVA (19%)", "${(totalHT * 0.19).toStringAsFixed(2)} DA"),
              const Divider(thickness: 1.5),
              _totalRow("TOTAL TTC", "${(totalHT * 1.19).toStringAsFixed(2)} DA", isBold: true),
            ],
          ),
        )
      ],
    );
  }

  // --- أدوات مساعدة تم تعديلها لتفادي الأخطاء ---
  Widget _addressBox(String title, String hint, double sw) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 5),
        Container(
          width: sw > 600 ? 350 : sw * 0.85,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200)),
          child: TextFormField(initialValue: hint, maxLines: 3, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(border: InputBorder.none)),
        ),
      ],
    );
  }

  Widget _totalRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 16 : 13)),
      ],
    );
  }

  Widget _editableSmallField(String label, String init, Function(String) onSet) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
        SizedBox(width: 80, child: TextFormField(initialValue: init, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(border: InputBorder.none, isDense: true), onChanged: onSet)),
      ],
    );
  }

  Widget _buildAddButton() {
    return TextButton.icon(onPressed: () => setState(() => items.add({"desc": "Nouveau...", "qty": 1, "price": 0.0})), icon: const Icon(Icons.add_circle_outline, size: 18), label: const Text("Ajouter ligne"));
  }
}

class _EditCell extends StatelessWidget {
  final String val;
  final Function(String) onSet;
  final bool isNum;
  const _EditCell(this.val, this.onSet, {this.isNum = false});
  @override
  Widget build(BuildContext context) {
    return TextFormField(initialValue: val, keyboardType: isNum ? TextInputType.number : TextInputType.text, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(10)), onChanged: onSet);
  }
}

class _CellHead extends StatelessWidget {
  final String t;
  const _CellHead(this.t);
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(12), child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 12)));
  }
}