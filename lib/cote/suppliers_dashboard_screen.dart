import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../cote/fournisseurs/add_supplier_screen.dart';
import '../cote/fournisseurs/edit_supplier_screen.dart'; // سنقوم بإنشاء هذا الملف الآن

class SupplierDashboardScreen extends StatelessWidget {
  const SupplierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('fournisseurs').orderBy('createdAt', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text("Erreur de chargement des données"));
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

            final suppliers = snapshot.data!.docs;

            double totalDebt = 0;
            int activeCount = 0;
            for (var doc in suppliers) {
              final data = doc.data() as Map<String, dynamic>;
              totalDebt += (data['Solde initial'] ?? 0.0).toDouble();
              if (data['isActive'] == true) activeCount++;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _HeaderSection(),
                  const SizedBox(height: 24),
                  _StatisticsCards(total: suppliers.length, active: activeCount, debt: totalDebt),
                  const SizedBox(height: 30),
                  _SuppliersTable(suppliers: suppliers),
                  const SizedBox(height: 30),
                  const _AlertCards(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Gestion des Fournisseurs", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
            Text("Registre centralisé de vos partenaires commerciaux", style: TextStyle(color: Colors.grey)),
          ],
        ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSupplierScreen())),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text("Ajouter un Fournisseur"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }
}

class _StatisticsCards extends StatelessWidget {
  final int total;
  final int active;
  final double debt;
  const _StatisticsCards({required this.total, required this.active, required this.debt});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard('Total Partenaires', total.toString(), Icons.business_center, Colors.blue),
        const SizedBox(width: 15),
        _buildStatCard('Dettes Globales', '${debt.toStringAsFixed(2)} DZD', Icons.account_balance_wallet, Colors.red),
        const SizedBox(width: 15),
        _buildStatCard('Comptes Actifs', active.toString(), Icons.verified_user, Colors.green),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuppliersTable extends StatelessWidget {
  final List<QueryDocumentSnapshot> suppliers;
  const _SuppliersTable({required this.suppliers});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('📝 Informations Détaillées', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
              columnSpacing: 25,
              columns: const [
                DataColumn(label: Text('Fournisseur')),
                DataColumn(label: Text('Responsable')),
                DataColumn(label: Text('Contact')),
                DataColumn(label: Text('ID Fiscal')),
                DataColumn(label: Text('Solde & Paiement')),
                DataColumn(label: Text('Statut')),
                DataColumn(label: Text('Actions')),
              ],
              rows: suppliers.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                return DataRow(cells: [
                  DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(data['nom'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(data['type'] ?? 'PME', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                  ])),
                  DataCell(Text(data['Nom du responsable'] ?? 'N/A')),
                  DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(data['telephone'] ?? '-', style: const TextStyle(fontSize: 12)),
                    Text(data['email'] ?? '-', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ])),
                  DataCell(Text(data['id_fiscal'] ?? '-', style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
                  DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('${data['Solde initial'] ?? 0} ${data['devise'] ?? 'DZD'}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    Text(data['methode_paiement'] ?? 'Espèces', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                  ])),
                  DataCell(Chip(
                    label: Text(data['isActive'] == true ? 'Actif' : 'Inactif', style: TextStyle(fontSize: 11, color: data['isActive'] == true ? Colors.green.shade900 : Colors.red.shade900)),
                    backgroundColor: data['isActive'] == true ? Colors.green.shade100 : Colors.red.shade100,
                  )),
                  DataCell(Row(
                    children: [
                      // ✅ تم تفعيل زر التعديل هنا لفتح شاشة التعديل وتمرير البيانات
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditSupplierScreen(
                                  supplierId: doc.id,
                                  initialData: data,
                                ),
                              ),
                            );
                          }
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => _showDeleteDialog(context, doc.id),
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer?"),
        content: const Text("Voulez-vous vraiment supprimer هذا المورد؟"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          TextButton(
              onPressed: () {
                FirebaseFirestore.instance.collection('fournisseurs').doc(id).delete();
                Navigator.pop(ctx);
              },
              child: const Text("Supprimer", style: TextStyle(color: Colors.red))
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
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade100)),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange),
          SizedBox(width: 15),
          Expanded(
            child: Text(
                "Note : Les données affichées sont synchronisées en temps réel avec Cloud Firestore.",
                style: TextStyle(color: Colors.deepOrange, fontSize: 13)
            ),
          ),
        ],
      ),
    );
  }
}