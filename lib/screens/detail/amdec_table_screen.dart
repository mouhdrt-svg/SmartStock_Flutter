import 'package:flutter/material.dart';

// ========================================================================
// 📊 نموذج بيانات AMDEC (لتنظيم البيانات)
// ========================================================================

class AmdecItem {
  String id; // معرف فريد
  String mode;
  int gravite;
  int occurrence;
  int detection;
  String action;
  String status; // 'done' or 'pending'

  AmdecItem({
    required this.id,
    required this.mode,
    required this.gravite,
    required this.occurrence,
    required this.detection,
    required this.action,
    required this.status,
  });

  int get rpn => gravite * occurrence * detection;
}

// ========================================================================
// 🖥️ واجهة الجدول (StatefulWidget)
// ========================================================================

class AmdecTableScreen extends StatefulWidget {
  const AmdecTableScreen({super.key});

  @override
  State<AmdecTableScreen> createState() => _AmdecTableScreenState();
}

class _AmdecTableScreenState extends State<AmdecTableScreen> {
  // 1. قائمة البيانات القابلة للتحديث
  List<AmdecItem> _amdecData = [
    AmdecItem(id: '1', mode: "Panne Serveur", gravite: 9, occurrence: 5, detection: 6, action: "Mise en place de Redondance", status: "done"),
    AmdecItem(id: '2', mode: "Erreur Stock (AI)", gravite: 6, occurrence: 7, detection: 4, action: "Audit & Formation", status: "done"),
    AmdecItem(id: '3', mode: "Fuite Données", gravite: 10, occurrence: 3, detection: 7, action: "Cryptage / Sécurité (À faire)", status: "pending"),
    AmdecItem(id: '4', mode: "Mauvaise Livraison", gravite: 7, occurrence: 4, detection: 3, action: "Vérification 2 étapes", status: "done"),
  ];

  String _searchQuery = ''; // 2. حالة نص البحث

  // ========================================================================
  // ⚙️ دوال إدارة البيانات
  // ========================================================================

  // دالة لتحديث عنصر موجود في القائمة
  void _updateAmdecItem(AmdecItem updatedItem) {
    setState(() {
      final index = _amdecData.indexWhere((item) => item.id == updatedItem.id);
      if (index != -1) {
        _amdecData[index] = updatedItem;
      }
    });
  }

  // دالة البحث والفلترة
  List<AmdecItem> get _filteredData {
    if (_searchQuery.isEmpty) {
      return _amdecData;
    }
    return _amdecData.where((item) {
      return item.mode.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // دالة جلب لون RPN
  Color getRpnColor(int rpn) {
    if (rpn >= 200) return Colors.red.shade400;
    if (rpn >= 100) return Colors.orange.shade400;
    return Colors.green.shade500;
  }

  // دالة جلب أيقونة الحالة
  Icon getStatusIcon(String status) {
    switch (status) {
      case "done":
        return const Icon(Icons.check_circle, color: Colors.green, size: 18);
      case "pending":
        return const Icon(Icons.schedule, color: Colors.orange, size: 18);
      default:
        return const Icon(Icons.info, color: Colors.grey, size: 18);
    }
  }

  // ========================================================================
  // 🖥️ واجهة المستخدم (Build)
  // ========================================================================

  @override
  Widget build(BuildContext context) {
    const Color cardColor = Color(0xFF282C3E);
    const Color textColor = Colors.white;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 💡 حقل البحث
          _buildSearchBar(cardColor, textColor),
          const SizedBox(height: 20),

          // 📊 الجدول الرئيسي
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.white12),
              columnSpacing: 12,
              horizontalMargin: 12,
              columns: const [
                DataColumn(label: Text("Mode Défaillance", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("G", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("O", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("D", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("RPN", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Action Corrective", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
              // عرض البيانات المفلترة
              rows: _filteredData.map((item) {
                return DataRow(
                  // ✅ تفعيل التعديل عند النقر على الصف
                    onSelectChanged: (isSelected) {
                      if (isSelected ?? false) {
                        _showEditDialog(context, item);
                      }
                    },
                    cells: [
                      DataCell(Text(item.mode, style: const TextStyle(color: Colors.white))),
                      DataCell(Text("${item.gravite}", style: const TextStyle(color: Colors.white))),
                      DataCell(Text("${item.occurrence}", style: const TextStyle(color: Colors.white))),
                      DataCell(Text("${item.detection}", style: const TextStyle(color: Colors.white))),
                      DataCell(Text("${item.rpn}", style: TextStyle(color: getRpnColor(item.rpn), fontWeight: FontWeight.bold))),
                      DataCell(
                        Row(
                          children: [
                            getStatusIcon(item.status),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(item.action,
                                  style: const TextStyle(color: Colors.white)),
                            )
                          ],
                        ),
                      ),
                    ]);
              }).toList(),
            ),
          ),

          if (_filteredData.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  _searchQuery.isEmpty ? "Aucun mode de défaillance trouvé." : "Aucun résultat trouvé pour '$_searchQuery'.",
                  style: const TextStyle(color: Colors.white54),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🔍 مكون شريط البحث
  // ----------------------------------------------------------------------

  Widget _buildSearchBar(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5),
        ],
      ),
      child: TextField(
        style: TextStyle(color: textColor),
        onChanged: (value) {
          // تحديث حالة البحث وإعادة بناء الجدول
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
    );
  }

  // ----------------------------------------------------------------------
  // ✏️ دالة عرض نافذة التعديل (Edit Dialog)
  // ----------------------------------------------------------------------

  void _showEditDialog(BuildContext context, AmdecItem item) {
    // المتحكمات (Controllers) لملء البيانات الحالية
    final modeController = TextEditingController(text: item.mode);
    final graviteController = TextEditingController(text: item.gravite.toString());
    final occurrenceController = TextEditingController(text: item.occurrence.toString());
    final detectionController = TextEditingController(text: item.detection.toString());
    final actionController = TextEditingController(text: item.action);
    String currentStatus = item.status;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateInternal) {
            return AlertDialog(
              backgroundColor: const Color(0xFF282C3E),
              title: Text("Modifier le Risque: ${item.mode}", style: const TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(modeController, "Mode de Défaillance", Icons.warning),
                    _buildNumericField(graviteController, "Gravité (G: 1-10)", Icons.thermostat),
                    _buildNumericField(occurrenceController, "Occurrence (O: 1-10)", Icons.repeat),
                    _buildNumericField(detectionController, "Détection (D: 1-10)", Icons.search_off),
                    _buildTextField(actionController, "Action Corrective", Icons.build),
                    const SizedBox(height: 15),

                    // اختيار حالة الإجراء (Status Dropdown)
                    Row(
                      children: [
                        const Text("Statut de l'Action:", style: TextStyle(color: Colors.white70)),
                        const SizedBox(width: 10),
                        DropdownButton<String>(
                          value: currentStatus,
                          dropdownColor: const Color(0xFF282C3E),
                          style: const TextStyle(color: Colors.white),
                          items: const [
                            DropdownMenuItem(value: 'pending', child: Text('En Cours (À faire)')),
                            DropdownMenuItem(value: 'done', child: Text('Complétée')),
                          ],
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setStateInternal(() {
                                currentStatus = newValue;
                              });
                            }
                          },
                        ),
                      ],
                    ),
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
                    final updatedItemData = AmdecItem(
                      id: item.id,
                      mode: modeController.text,
                      gravite: int.tryParse(graviteController.text) ?? item.gravite,
                      occurrence: int.tryParse(occurrenceController.text) ?? item.occurrence,
                      detection: int.tryParse(detectionController.text) ?? item.detection,
                      action: actionController.text,
                      status: currentStatus,
                    );

                    _updateAmdecItem(updatedItemData);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
                  child: const Text('Enregistrer', style: TextStyle(color: Colors.black)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // دوال مساعدة لإنشاء حقول الإدخال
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