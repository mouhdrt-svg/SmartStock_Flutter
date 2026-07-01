import 'package:flutter/material.dart';

class BlScreen extends StatefulWidget {
  const BlScreen({super.key});

  @override
  State<BlScreen> createState() => _BlScreenState();
}

class _BlScreenState extends State<BlScreen> {
  // بيانات الشركة (Expéditeur) - أصبحت الآن متغيرة
  String companyName = "NOM DE VOTRE ENTREPRISE";
  String companyDetails = "Adresse: Ville, Algérie\nTél: 000 00 00 00\nNIF/AI: 0000000000";

  // بيانات وصل التسليم (BL)
  String blNumber = "BL-2026/0000";
  String dateBL = "08/01/2026";
  String modeTransport = "[Mode Transport]";
  String chauffeurName = "[Nom Chauffeur]";
  String immatriculation = "[Matricule]";

  List<Map<String, dynamic>> items = [
    {"ref": "REF-001", "desc": "Exemple d'article", "qty": 0, "unite": "U", "poids": "0kg"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Bon de Livraison Personnalisable", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          _buildActionButton(Icons.save, "Enregistrer", Colors.blue),
          _buildActionButton(Icons.picture_as_pdf, "Télécharger", Colors.red),
          const SizedBox(width: 15),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Center(
          child: Container(
            width: 900,
            padding: const EdgeInsets.all(50),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 15)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const Divider(height: 50, thickness: 1.5),
                _buildLogisticsSection(),
                const SizedBox(height: 30),
                _buildPartiesSection(), // هنا تم إضافة التعديل لبيانات شركتك
                const SizedBox(height: 40),
                const Text("DÉTAILS DE LA LIVRAISON", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 10),
                _buildItemsTable(),
                _buildAddButton(),
                const SizedBox(height: 50),
                _buildFooterSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("BON DE LIVRAISON", style: TextStyle(fontSize: 35, fontWeight: FontWeight.w900, color: Colors.orange)),
            const SizedBox(height: 5),
            _editableRow("N° DOCUMENT: ", blNumber, (val) => blNumber = val),
            _editableRow("DATE: ", dateBL, (val) => dateBL = val),
          ],
        ),
        const Icon(Icons.local_shipping_rounded, size: 85, color: Colors.orange),
      ],
    );
  }

  Widget _buildLogisticsSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.05), border: Border.all(color: Colors.orange.shade200)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _logisticsItem("Transporteur", modeTransport, (val) => modeTransport = val),
          _logisticsItem("Chauffeur", chauffeurName, (val) => chauffeurName = val),
          _logisticsItem("Immatriculation", immatriculation, (val) => immatriculation = val),
        ],
      ),
    );
  }

  // تعديل قسم الأطراف ليصبح الطرفان قابلين للتعديل
  Widget _buildPartiesSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // بيانات شركتك (اصبحت قابلة للتعديل الان)
        _addressBox("EXPÉDITEUR (Votre Entreprise)", companyName, true, details: companyDetails, onNameChanged: (v) => companyName = v, onDetailsChanged: (v) => companyDetails = v),
        // بيانات الزبون
        _addressBox("DESTINATAIRE (Client)", "Nom du Client: [Modifier]", true, details: "Adresse: [Modifier]\nTél: [Modifier]"),
      ],
    );
  }

  Widget _addressBox(String title, String name, bool editable, {String? details, Function(String)? onNameChanged, Function(String)? onDetailsChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
      const SizedBox(height: 5),
      Container(
        width: 380,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(4)),
        child: Column(
          children: [
            TextFormField(
              initialValue: name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.orange),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: "Nom de l'entreprise"),
              onChanged: onNameChanged,
            ),
            const Divider(),
            TextFormField(
              initialValue: details,
              maxLines: 3,
              style: const TextStyle(fontSize: 13, height: 1.4),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: "Détails (Adresse, Tél...)"),
              onChanged: onDetailsChanged,
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildItemsTable() {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      columnWidths: const {
        0: FlexColumnWidth(1.5),
        1: FlexColumnWidth(4),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1.5),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.orange.shade800),
          children: const [_CellHead("Référence"), _CellHead("Désignation"), _CellHead("Qté"), _CellHead("Unité"), _CellHead("Poids Tot")],
        ),
        for (int i = 0; i < items.length; i++)
          TableRow(
            children: [
              _EditCell(items[i]['ref'], (val) => items[i]['ref'] = val),
              _EditCell(items[i]['desc'], (val) => items[i]['desc'] = val),
              _EditCell(items[i]['qty'].toString(), (val) => items[i]['qty'] = int.tryParse(val) ?? 0, isNum: true),
              _EditCell(items[i]['unite'], (val) => items[i]['unite'] = val),
              _EditCell(items[i]['poids'], (val) => items[i]['poids'] = val),
            ],
          ),
      ],
    );
  }

  Widget _buildFooterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Observations / Conditions de livraison:", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextFormField(
          maxLines: 2,
          decoration: const InputDecoration(hintText: "Ajouter des notes...", border: OutlineInputBorder()),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _signatureZone("Le Chauffeur"),
            _signatureZone("Visa Entrepôt"),
            _signatureZone("Réception Client"),
          ],
        ),
      ],
    );
  }

  // Helpers
  Widget _editableRow(String label, String value, Function(String) onSet) {
    return Row(children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(width: 150, child: TextFormField(initialValue: value, onChanged: onSet, decoration: const InputDecoration(border: InputBorder.none, isDense: true))),
    ]);
  }

  Widget _logisticsItem(String title, String val, Function(String) onSet) {
    return Column(children: [
      Text(title, style: const TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
      SizedBox(width: 120, child: TextFormField(initialValue: val, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12), onChanged: onSet, decoration: const InputDecoration(border: InputBorder.none))),
    ]);
  }

  Widget _signatureZone(String title) {
    return Column(children: [
      Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      Container(height: 70, width: 180, decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300))),
    ]);
  }

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
      ),
    );
  }

  Widget _buildAddButton() {
    return TextButton.icon(onPressed: () => setState(() => items.add({"ref": "", "desc": "", "qty": 0, "unite": "U", "poids": ""})), icon: const Icon(Icons.add), label: const Text("Ajouter un article"));
  }
}

class _EditCell extends StatelessWidget {
  final String val;
  final Function(String) onSet;
  final bool isNum;
  const _EditCell(this.val, this.onSet, {this.isNum = false});
  @override
  Widget build(BuildContext context) {
    return TextFormField(initialValue: val, keyboardType: isNum ? TextInputType.number : TextInputType.text, textAlign: isNum ? TextAlign.center : TextAlign.left, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(8)), onChanged: onSet);
  }
}

class _CellHead extends StatelessWidget {
  final String t;
  const _CellHead(this.t);
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(10), child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)));
  }
}