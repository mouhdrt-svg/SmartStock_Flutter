import 'package:flutter/material.dart';
import 'add_supplier_screen.dart'; // Importation relative maintenue

// Modèle de données simple pour les fournisseurs
class Supplier {
  final String name;
  final String contact;
  final double balance;
  final bool isActive;
  final String lastDate;

  Supplier(this.name, this.contact, this.balance, this.isActive, this.lastDate);
}

// Données fictives pour l'affichage (Traduites)
final List<Supplier> suppliersData = [
  Supplier('Société Al-Amal', 'Ahmed Kamal', -12500.0, true, '2025-10-25'),
  Supplier('Institution An-Nour', 'Fatima Zohra', 7800.0, true, '2025-09-10'),
  Supplier('Commerce Al-Rafidain', 'Ali Abdelkader', 0.0, false, '2024-05-15'),
  Supplier('Fourniture Moyen-Orient', 'Khaled Al-Salem', -3200.5, true, '2025-10-30'),
];

// Écran du Tableau de Bord des Fournisseurs (SupplierDashboardScreen)
class SupplierDashboardScreen extends StatelessWidget {
  const SupplierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Changement à LTR pour le français
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F7FA), // Couleur de fond claire
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Barre de titre et boutons
              _HeaderSection(),
              SizedBox(height: 24),
              // 2. Zone de statistiques (Mini-Dashboard)
              _StatisticsCards(),
              SizedBox(height: 30),
              // 3. Tableau de données détaillé (Table View)
              _SuppliersTable(),
              SizedBox(height: 30),
              // 4. Zone de cartes d'alerte (Attirer l'attention)
              _AlertCards(),
            ],
          ),
        ),
      ),
    );
  }
}

// === Construction des sous-éléments ===

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          "Fournisseurs", // الترجمة: الموردون
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
        ),
        const Spacer(),
        SizedBox(
          width: 300,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const TextField(
              textAlign: TextAlign.left, // Ajusté à LTR
              decoration: InputDecoration(
                hintText: "Rechercher par nom de fournisseur ou téléphone...", // الترجمة: ابحث باسم المورد أو الهاتف...
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSupplierScreen()),
            );
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text("Ajouter un nouveau fournisseur"), // الترجمة: أضف مورد جديد
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 2,
          ),
        ),
      ],
    );
  }
}

class _StatisticsCards extends StatelessWidget {
  const _StatisticsCards();

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 36),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Ajusté à LTR
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard('Total Fournisseurs', suppliersData.length.toString(), Icons.people_outline, Colors.blueAccent), // الترجمة
        const SizedBox(width: 20),
        _buildStatCard('Total Dettes', '-\$16,000', Icons.monetization_on_outlined, Colors.redAccent), // الترجمة
        const SizedBox(width: 20),
        _buildStatCard('Fournisseurs Actifs', suppliersData.where((s) => s.isActive).length.toString(), Icons.check_circle_outline, Colors.greenAccent), // الترجمة
      ],
    );
  }
}

class _SuppliersTable extends StatelessWidget {
  const _SuppliersTable();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Ajusté à LTR
        children: [
          const Text(
            '📝 Liste des Fournisseurs', // الترجمة
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.left, // Ajusté à LTR
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 40.0,
              dataRowMinHeight: 40.0,
              dataRowMaxHeight: 50.0,
              columns: const [
                DataColumn(label: Text('Nom', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة
                DataColumn(label: Text('Contact', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة
                DataColumn(label: Text('Solde', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true), // الترجمة
                DataColumn(label: Text('Statut', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة
                DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))), // الترجمة
              ],
              rows: suppliersData
                  .map(
                    (supplier) => DataRow(cells: [
                  DataCell(Text(supplier.name)),
                  DataCell(Text(supplier.contact)),
                  DataCell(
                    Text(
                      '${supplier.balance > 0 ? '+' : '-'} \$${supplier.balance.abs().toStringAsFixed(2)}',
                      style: TextStyle(color: supplier.balance > 0 ? Colors.red : Colors.green.shade700, fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataCell(
                    Chip(
                      label: Text(supplier.isActive ? 'Actif' : 'Inactif', style: TextStyle(color: supplier.isActive ? Colors.green.shade900 : Colors.red.shade900)), // الترجمة
                      backgroundColor: supplier.isActive ? Colors.green.shade100 : Colors.red.shade100,
                    ),
                  ),
                  DataCell(
                    PopupMenuButton<String>(
                      onSelected: (String result) {
                        // TODO: Fonction de gestion des actions
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(value: 'view', child: Text('Afficher les détails')), // الترجمة
                        const PopupMenuItem<String>(value: 'edit', child: Text('Modifier')), // الترجمة
                        const PopupMenuItem<String>(value: 'delete', child: Text('Supprimer')), // الترجمة
                      ],
                      icon: const Icon(Icons.more_vert, color: Colors.grey),
                    ),
                  ),
                ]),
              )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCards extends StatelessWidget {
  const _AlertCards();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Ajusté à LTR
      children: [
        const Text(
          "⚠️ Fournisseurs nécessitant une révision", // الترجمة
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
        ),
        const SizedBox(height: 10),
        Card(
          color: Colors.orange.shade50,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: const ListTile(
            // Changer l'icône principale pour LTR
            trailing: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 30),
            title: Text('Commerce Al-Rafidain', textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold)), // الترجمة ومحاذاة LTR
            subtitle: Text('Aucune transaction depuis 6 mois. Solde nul.', textAlign: TextAlign.left), // الترجمة ومحاذاة LTR
            leading: Icon(Icons.arrow_forward_ios),
          ),
        ),
      ],
    );
  }
}