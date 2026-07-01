import 'package:flutter/material.dart';

// ========================================================================
// 🛠️ نموذج بيانات المخاطر (لتخزين بيانات AMDEC)
// ========================================================================

class AmdecItem {
  String mode;
  int g; // Gravité
  int o; // Occurrence
  int d; // Détection
  String action;

  AmdecItem({required this.mode, required this.g, required this.o, required this.d, required this.action});

  int get rpn => g * o * d;
}

// ========================================================================
// 🖥️ واجهة AMDEC (تم تحويلها إلى Stateful لتشغيل الميزات)
// ========================================================================

class AmdecScreen extends StatefulWidget {
  const AmdecScreen({super.key});

  @override
  State<AmdecScreen> createState() => _AmdecScreenState();
}

class _AmdecScreenState extends State<AmdecScreen> {
  // 1. حالة قائمة المخاطر
  List<AmdecItem> _amdecData = [
    AmdecItem(mode: "Panne Serveur", g: 9, o: 5, d: 6, action: "Mise en place de Redondance"),
    AmdecItem(mode: "Erreur Stock (AI)", g: 6, o: 7, d: 4, action: "Audit & Formation"),
    AmdecItem(mode: "Fuite Données", g: 10, o: 3, d: 7, action: "Cryptage / Sécurité (À faire)"),
    AmdecItem(mode: "Mauvaise Livraison", g: 7, o: 4, d: 3, action: "Vérification 2 étapes"),
  ];

  // 2. حالة نص البحث
  String _searchQuery = '';

  // ========================================================================
  // ⚙️ وظائف إدارة البيانات
  // ========================================================================

  // دالة إضافة خطر جديد
  void _addAmdecItem(AmdecItem newItem) {
    setState(() {
      _amdecData.add(newItem);
    });
  }

  // دالة لفلترة المخاطر حسب البحث
  List<AmdecItem> get _filteredData {
    if (_searchQuery.isEmpty) {
      return _amdecData;
    }
    return _amdecData.where((item) {
      return item.mode.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // ========================================================================
  // 🛠️ البناء الرئيسي (Build Method)
  // ========================================================================

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color primaryTextColor = Colors.white;

    // حساب Criticité Max الحالية
    final maxRpn = _amdecData.isEmpty ? 0 : _amdecData.map((e) => e.rpn).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Analyse AMDEC", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // ✅ تشغيل زر إضافة وضع خلل جديد
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.orangeAccent),
            onPressed: () => _showAddDialog(context), // استدعاء دالة الإضافة
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. لوحة ملخص المخاطر (تستخدم maxRpn المحسوب)
            _buildRiskSummary(cardBackgroundColor, primaryTextColor, maxRpn),
            const SizedBox(height: 30),

            // 2. الفلترة والبحث (محدثة لاستقبال البحث)
            _buildTableFilter(cardBackgroundColor, primaryTextColor),
            const SizedBox(height: 15),

            // 3. الجدول التفصيلي (يستخدم البيانات المفلترة)
            _buildAmdecTable(cardBackgroundColor, primaryTextColor, _filteredData),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 1. لوحة ملخص المخاطر (Risk Summary)
  // ----------------------------------------------------------------------
  Widget _buildRiskSummary(Color cardColor, Color textColor, int maxRpn) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
              icon: Icons.dangerous_outlined,
              title: "Criticité Max (RPN)",
              value: "$maxRpn", // ✅ قيمة حقيقية
              color: Colors.redAccent),
          const VerticalDivider(color: Colors.white12),
          _buildSummaryItem(
              icon: Icons.gpp_good_outlined,
              title: "Actions Complétées",
              value: "8 / ${_amdecData.length}",
              color: Colors.greenAccent),
          const VerticalDivider(color: Colors.white12),
          _buildSummaryItem(
              icon: Icons.psychology_outlined,
              title: "Évaluation AI (Priorité)",
              value: maxRpn > 300 ? "Extrême" : maxRpn > 150 ? "Haute" : "Modérée", // تقييم مبني على RPN
              color: maxRpn > 300 ? Colors.redAccent : Colors.orangeAccent),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({required IconData icon, required String title, required String value, required Color color}) {
    // ... (نفس الكود، لا تغيير هنا)
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 5),
        Text(title, style: TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ----------------------------------------------------------------------
  // 2. الفلترة والبحث (مفعلة)
  // ----------------------------------------------------------------------

  Widget _buildTableFilter(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: TextStyle(color: textColor),
              // ✅ تشغيل ميزة البحث
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Rechercher un Mode de Défaillance...",
                hintStyle: TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 20),
          // زر فلترة (Filtrer)
          PopupMenuButton<String>(
            onSelected: (String result) {
              // Gérer l'option de filtre sélectionnée
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'critique', child: Text('Critique > 300', style: TextStyle(color: Colors.red))),
              const PopupMenuItem<String>(value: 'haute', child: Text('Haute > 150', style: TextStyle(color: Colors.orange))),
              const PopupMenuItem<String>(value: 'faible', child: Text('Faible < 150', style: TextStyle(color: Colors.green))),
            ],
            icon: const Icon(Icons.filter_list, color: Colors.white),
            tooltip: 'Filtrer par Criticité',
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 3. جدول AMDEC التفصيلي (يستخدم البيانات المفلترة)
  // ----------------------------------------------------------------------

  Widget _buildAmdecTable(Color cardColor, Color textColor, List<AmdecItem> data) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          // رأس الجدول (نفس الكود)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
            child: Row(
              children: const [
                Expanded(flex: 3, child: Text("Mode Défaillance", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                Expanded(child: Text("Gravité", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                Expanded(child: Text("Occur.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                Expanded(child: Text("Détec.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                Expanded(child: Text("RPN", textAlign: TextAlign.center, style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text("Action Corrective", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          const Divider(color: Colors.white12),

          // ✅ بناء الصفوف بناءً على البيانات المفلترة
          ...data.map((item) => _buildAmdecRow(item, textColor)).toList(),

          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                _searchQuery.isEmpty ? "Aucun mode de défaillance n'a été ajouté." : "Aucun résultat trouvé pour '$_searchQuery'.",
                style: TextStyle(color: Colors.white54),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAmdecRow(AmdecItem item, Color textColor) {
    final criticite = item.rpn;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(item.mode, style: TextStyle(color: textColor, fontWeight: FontWeight.w600))),
          Expanded(child: Text("${item.g}", textAlign: TextAlign.center, style: TextStyle(color: textColor))),
          Expanded(child: Text("${item.o}", textAlign: TextAlign.center, style: TextStyle(color: textColor))),
          Expanded(child: Text("${item.d}", textAlign: TextAlign.center, style: TextStyle(color: textColor))),
          Expanded(
            child: Text(
              "$criticite",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: criticite > 300
                    ? Colors.redAccent
                    : criticite > 150
                    ? Colors.orangeAccent
                    : Colors.greenAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // زر "تعديل" أو أيقونة حالة الإجراء
                Icon(
                  item.action.contains("À faire") ? Icons.pending_actions : Icons.check_circle,
                  color: item.action.contains("À faire") ? Colors.grey : Colors.green.shade400,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    item.action,
                    style: TextStyle(color: item.action.contains("À faire") ? Colors.white70 : Colors.green.shade400, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // ----------------------------------------------------------------------
  // ➕ دالة عرض نافذة الإضافة (Add Dialog)
  // ----------------------------------------------------------------------

  void _showAddDialog(BuildContext context) {
    final modeController = TextEditingController();
    final gController = TextEditingController();
    final oController = TextEditingController();
    final dController = TextEditingController();
    final actionController = TextEditingController(text: "À faire");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF282C3E),
          title: const Text("Ajouter un Nouveau Risque AMDEC", style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(modeController, "Mode de Défaillance", Icons.warning),
                _buildNumericField(gController, "Gravité (G: 1-10)", Icons.thermostat),
                _buildNumericField(oController, "Occurrence (O: 1-10)", Icons.repeat),
                _buildNumericField(dController, "Détection (D: 1-10)", Icons.search_off),
                _buildTextField(actionController, "Action Corrective", Icons.build),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () {
                final newMode = modeController.text;
                final newG = int.tryParse(gController.text) ?? 0;
                final newO = int.tryParse(oController.text) ?? 0;
                final newD = int.tryParse(dController.text) ?? 0;
                final newAction = actionController.text;

                if (newMode.isNotEmpty && newG > 0 && newO > 0 && newD > 0) {
                  _addAmdecItem(AmdecItem(mode: newMode, g: newG, o: newO, d: newD, action: newAction));
                  Navigator.pop(context);
                } else {
                  // عرض رسالة خطأ بسيطة
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Veuillez remplir tous les champs correctement.")));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
              child: const Text('Ajouter le Risque', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
          focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.orangeAccent)),
        ),
      ),
    );
  }

  Widget _buildNumericField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
          focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.orangeAccent)),
        ),
      ),
    );
  }
}