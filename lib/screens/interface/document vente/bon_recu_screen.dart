import 'package:flutter/material.dart';

class BonRecuScreen extends StatefulWidget {
  const BonRecuScreen({super.key});

  @override
  State<BonRecuScreen> createState() => _BonRecuScreenState();
}

class _BonRecuScreenState extends State<BonRecuScreen> {
  // بيانات وصل الاستلام القابلة للتعديل
  String recuNumber = "BR-2024/085";
  String commandeRef = "CMD-2024-001";
  String fournisseurInfo = "Fournisseur: [Modifier Nom]\nAdresse: [Modifier]\nTéléphone: [Modifier]";

  List<Map<String, dynamic>> items = [
    {"desc": "Article A", "qty_cmd": 10, "qty_recu": 10, "obs": "Conforme"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text("Créer Bon de Réception (Édition)", style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.blue),
            onPressed: () => _showSnackBar("Bon de réception enregistré"),
          ),
          IconButton(
            icon: const Icon(Icons.print, color: Colors.green),
            onPressed: () => _showSnackBar("Impression en cours..."),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const Divider(height: 60),
                _buildEditableInfoSection(),
                const SizedBox(height: 40),
                const Text("DÉTAILS DES ARTICLES REÇUS", style: TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                const SizedBox(height: 15),
                _buildEditableTable(),
                _buildAddRowButton(),
                const SizedBox(height: 60),
                _buildSignaturesSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // رأس الوصل
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("BON DE RÉCEPTION", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal)),
            const SizedBox(height: 10),
            _buildSmallField("N° REÇU: ", recuNumber, (val) => recuNumber = val),
            _buildSmallField("REF COMMANDE: ", commandeRef, (val) => commandeRef = val),
          ],
        ),
        const Icon(Icons.inventory_2_outlined, size: 70, color: Colors.teal),
      ],
    );
  }

  Widget _buildSmallField(String label, String initialValue, Function(String) onChanged) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(
          width: 150,
          child: TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.only(left: 5)),
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }

  // قسم معلومات المورد قابل للتعديل
  Widget _buildEditableInfoSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _infoBox("ENTREPRISE (Réceptionnaire)", "SARL EL AMEL\nMagasin Central - Alger", editable: false),
        _infoBox("PROVENANCE (Fournisseur)", fournisseurInfo, editable: true, onChanged: (val) => fournisseurInfo = val),
      ],
    );
  }

  Widget _infoBox(String title, String content, {required bool editable, Function(String)? onChanged}) {
    return SizedBox(
      width: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: Colors.teal.shade50,
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
          ),
          const SizedBox(height: 10),
          editable
              ? TextFormField(
            initialValue: content,
            maxLines: 3,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              fillColor: Colors.grey.shade50,
              filled: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: onChanged,
          )
              : Text(content, style: const TextStyle(height: 1.5, fontSize: 13)),
        ],
      ),
    );
  }

  // جدول استلام السلع
  Widget _buildEditableTable() {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade400),
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(1.5),
        2: FlexColumnWidth(1.5),
        3: FlexColumnWidth(3),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.teal.shade700),
          children: const [
            _CellHeader("Désignation Article", Colors.white),
            _CellHeader("Qté Cmd", Colors.white),
            _CellHeader("Qté Reçu", Colors.white),
            _CellHeader("Observations", Colors.white),
          ],
        ),
        for (int i = 0; i < items.length; i++)
          TableRow(
            children: [
              _EditableCell(items[i]['desc'], (val) => items[i]['desc'] = val),
              _EditableCell(items[i]['qty_cmd'].toString(), (val) => items[i]['qty_cmd'] = int.tryParse(val) ?? 0, isNumber: true),
              _EditableCell(items[i]['qty_recu'].toString(), (val) => setState(() => items[i]['qty_recu'] = int.tryParse(val) ?? 0), isNumber: true),
              _EditableCell(items[i]['obs'], (val) => items[i]['obs'] = val),
            ],
          ),
      ],
    );
  }

  Widget _buildAddRowButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkWell(
        onTap: () => setState(() => items.add({"desc": "", "qty_cmd": 0, "qty_recu": 0, "obs": ""})),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(Icons.add_box, color: Colors.teal), SizedBox(width: 5), Text("Ajouter un article")],
        ),
      ),
    );
  }

  // قسم التوقيعات
  Widget _buildSignaturesSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _signatureBlock("Signature Livreur (Chauffeur)"),
        _signatureBlock("Signature Magasinier (Réception)"),
      ],
    );
  }

  Widget _signatureBlock(String title) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        const SizedBox(height: 10),
        Container(
          height: 80, width: 200,
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(5)),
          child: const Center(child: Text("Cachet ici", style: TextStyle(color: Colors.grey, fontSize: 10))),
        ),
      ],
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.teal));
  }
}

class _EditableCell extends StatelessWidget {
  final String value;
  final Function(String) onChanged;
  final bool isNumber;
  const _EditableCell(this.value, this.onChanged, {this.isNumber = false});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      textAlign: isNumber ? TextAlign.center : TextAlign.left,
      style: const TextStyle(fontSize: 12),
      decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(8)),
      onChanged: onChanged,
    );
  }
}

class _CellHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _CellHeader(this.title, this.color);
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(10), child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 12)));
  }
}