import 'package:flutter/material.dart';
// استيراد مكتبة fl_chart إذا كنت تستخدمها للرسوم البيانية في هذا الملف
// import 'package:fl_chart/fl_chart.dart';
import 'package:smartstock/modals/add_new_client_dialog.dart'; // استيراد النافذة المنبثقة

class ClientDashboardScreen extends StatelessWidget {
  const ClientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Utiliser LayoutBuilder pour connaître la taille de l'écran et déterminer si nous sommes sur Desktop
    return LayoutBuilder(
      builder: (context, constraints) {
        // L'écran est considéré comme "grand" si sa largeur est supérieure à 800px
        if (constraints.maxWidth > 800) {
          // 💡 Passer context ici
          return _buildDesktopLayout(context);
        } else {
          return _buildMobileLayout();
        }
      },
    );
  }

  // ===================================================================
  // 💻 Conception de l'écran large (Desktop Layout)
  // ===================================================================

  Widget _buildDesktopLayout(BuildContext context) { // 💡 BuildContext est ajouté
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Couleur de fond claire
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section de gauche: Panneau de filtres de recherche
          _buildFiltersPanel(),

          // Section de droite: Contenu principal (tableaux et cartes)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // 💡 Passer context ici
                    _buildHeaderWithActionButton(context),
                    const SizedBox(height: 24),

                    // 1. Cartes d'information
                    _buildInfoCards(),

                    const SizedBox(height: 30),

                    const Text(
                      'Liste des Clients', // الترجمة: قائمة العملاء
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                    ),
                    const SizedBox(height: 16),

                    // 2. Tableau des clients
                    _buildClientsTable(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 💡 Fonction qui combine l'en-tête et le bouton d'action
  Widget _buildHeaderWithActionButton(BuildContext context) { // 💡 BuildContext est ajouté
    const Color primaryColor = Color(0xFF4CAF50); // Couleur verte

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Titre
        const Text(
          "Tableau de Bord Clients", // الترجمة: لوحة تحكم العملاء
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
        ),

        // 2. Nouveau bouton "Ajouter un client"
        ElevatedButton.icon(
          onPressed: () {
            // 💡 Logique pour ouvrir la fenêtre modale (showDialog)
            showDialog(
              context: context, // Utiliser context pour ouvrir la fenêtre
              builder: (BuildContext context) {
                return const AddNewClientDialog();
              },
            );
          },
          icon: const Icon(Icons.person_add_alt_1_outlined, color: Colors.white, size: 20),
          label: const Text(
            "Ajouter un nouveau client", // الترجمة: إضافة عميل جديد
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 8,
          ),
        ),
      ],
    );
  }


  // ===================================================================
  // 📱 Conception de l'écran petit (Mobile Layout) - Mise en page simple de secours
  // ===================================================================

  Widget _buildMobileLayout() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Text(
          "Écran Clients - Pour un meilleur affichage, veuillez utiliser un navigateur avec une plus grande largeur.", // الترجمة: شاشة العملاء - لعرض أفضل، يرجى استخدام متصفح بسعة عرض أكبر.
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }

  // ===================================================================
  // ⚙️ Fonctions auxiliaires (Helper Methods)
  // ===================================================================

  // --- Fonction du panneau de filtres latéral ---
  Widget _buildFiltersPanel() {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Filtres de Recherche", // الترجمة: مرشحات البحث
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)),
          ),
          const Divider(height: 20),
          // Exemple de champ de recherche
          const TextField(
            decoration: InputDecoration(
              labelText: "Nom/Code du client", // الترجمة: اسم العميل/الرمز
              prefixIcon: Icon(Icons.person_search, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
              isDense: true,
            ),
          ),
          const SizedBox(height: 15),
          // Exemple de liste déroulante
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: "Type de client", // الترجمة: نوع العميل
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              isDense: true,
            ),
            value: 'All',
            items: const [
              DropdownMenuItem(value: 'All', child: Text('Tous')), // الترجمة: الكل
              DropdownMenuItem(value: 'VIP', child: Text('VIP')),
              DropdownMenuItem(value: 'Regular', child: Text('Régulier')), // الترجمة: عادي
            ],
            onChanged: (value) {},
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.filter_alt),
            label: const Text("Appliquer le filtre"), // الترجمة: تطبيق الفلترة
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 40),
            ),
          ),
        ],
      ),
    );
  }

  // --- Fonction des cartes d'information ---
  Widget _buildInfoCards() {
    return Row(
      children: [
        _buildStatCard("Clients Totaux", "712", Icons.people_alt, Colors.blueAccent), // الترجمة: إجمالي العملاء
        const SizedBox(width: 16),
        _buildStatCard("Clients Actifs", "589", Icons.check_circle_outline, Colors.green), // الترجمة: عملاء نشطون
        const SizedBox(width: 16),
        _buildStatCard("Commandes Moyennes", "5.2", Icons.shopping_bag_outlined, Colors.orange), // الترجمة: متوسط الطلبات
        const SizedBox(width: 16),
        _buildStatCard("Ventes ce Mois-ci", "\$12,340", Icons.attach_money, Colors.purple), // الترجمة: المبيعات لهذا الشهر
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  Icon(icon, color: color, size: 28),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Fonction du tableau des clients ---
  Widget _buildClientsTable() {
    // Données fictives du tableau
    final List<Map<String, dynamic>> clientsData = [
      {"name": "Mohamed Ali", "phone": "0555123456", "status": "Actif", "orders": 15, "city": "Alger"}, // الترجمة: نشط, الجزائر
      {"name": "Fatima Zohra", "phone": "0770987654", "status": "Actif", "orders": 8, "city": "Oran"}, // الترجمة: نشط, وهران
      {"name": "Ahmed Ben Youcef", "phone": "0661234567", "status": "Inactif", "orders": 2, "city": "Constantine"}, // الترجمة: غير نشط, قسنطينة
      {"name": "Layla Mourad", "phone": "0556789012", "status": "VIP", "orders": 35, "city": "Annaba"}, // الترجمة: عنابة
      {"name": "Omar Farouk", "phone": "0777112233", "status": "Actif", "orders": 10, "city": "Sétif"}, // الترجمة: نشط, سطيف
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.resolveWith((states) => Colors.grey.shade100),
          columnSpacing: 40,
          columns: const [
            DataColumn(label: Text('Nom', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة: الاسم
            DataColumn(label: Text('Téléphone', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة: الهاتف
            DataColumn(label: Text('Statut', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة: الحالة
            DataColumn(label: Text('Nbre Commandes', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)), // الترجمة: عدد الطلبات
            DataColumn(label: Text('Ville', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة: المدينة
            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة: إجراءات
          ],
          rows: clientsData.map((client) {
            Color statusColor;
            String statusText = client['status']; // نستخدم النص الفرنسي مباشرة

            switch (statusText) {
              case 'VIP':
                statusColor = Colors.purple;
                break;
              case 'Actif':
                statusColor = Colors.green;
                break;
              default: // Inactif
                statusColor = Colors.red;
            }

            return DataRow(cells: [
              DataCell(Text(client['name'])),
              DataCell(Text(client['phone'])),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 12),
                  ),
                ),
              ),
              DataCell(Text(client['orders'].toString(), textAlign: TextAlign.center)),
              DataCell(Text(client['city'])),
              DataCell(
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: () {}),
                  ],
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}