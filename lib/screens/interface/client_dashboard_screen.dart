import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drm_ai/modals/add_new_client_dialog.dart';

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopLayout(context);
        } else {
          return _buildMobileLayout();
        }
      },
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFiltersPanel(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildHeaderWithActionButton(context),
                    const SizedBox(height: 24),
                    _buildLiveInfoCards(),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Liste des Clients',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                        ),
                        if (searchQuery.isNotEmpty)
                          Text("Résultats pour : $searchQuery",
                              style: const TextStyle(color: Colors.blueGrey, fontStyle: FontStyle.italic)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLiveClientsTable(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersPanel() {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Recherche & Filtres", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4CAF50))),
          const Divider(),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => searchQuery = value.trim().toLowerCase()),
            decoration: InputDecoration(
              labelText: "Rechercher...",
              prefixIcon: const Icon(Icons.search, color: Colors.green),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () {
                _searchController.clear();
                setState(() => searchQuery = "");
              })
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveClientsTable() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('clients').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Erreur de connexion"));
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator(color: Colors.green));

        final allDocs = snapshot.data!.docs;

        // تحويل آمن للبيانات لتجنب TypeError: type 'int' is not a subtype of type 'String'
        final filteredDocs = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? "").toString().toLowerCase();
          final phone = (data['phone'] ?? "").toString();
          return name.contains(searchQuery) || phone.contains(searchQuery);
        }).toList();

        if (filteredDocs.isEmpty) {
          return const Center(child: Padding(padding: EdgeInsets.all(40.0), child: Text("Aucun client trouvé.")));
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SizedBox(
            width: double.infinity,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
              columns: const [
                DataColumn(label: Text('Nom')),
                DataColumn(label: Text('Téléphone')),
                DataColumn(label: Text('Statut')),
                DataColumn(label: Text('Ville')),
                DataColumn(label: Text('Actions')),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                // ✅ الإصلاح الجوهري: تحويل كل القيم القادمة إلى String فوراً
                String name = (data['name'] ?? 'Inconnu').toString();
                String phone = (data['phone'] ?? '---').toString();
                String city = (data['city'] ?? '---').toString();
                String status = (data['type de client'] ?? 'Actif').toString();

                Color statusColor = status == 'VIP' ? Colors.purple : Colors.green;

                return DataRow(cells: [
                  DataCell(Text(name)),
                  DataCell(Text(phone)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  DataCell(Text(city)),
                  DataCell(
                    Row(
                      children: [
                        IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: () {}),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _confirmDelete(context, doc.id),
                        ),
                      ],
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveInfoCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('clients').snapshots(),
      builder: (context, snapshot) {
        int total = snapshot.hasData ? snapshot.data!.docs.length : 0;
        int vip = 0;
        if (snapshot.hasData) {
          vip = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['type de client'] ?? "").toString() == 'VIP';
          }).length;
        }
        return Row(
          children: [
            _buildStatCard("Clients Totaux", total.toString(), Icons.people_alt, Colors.blueAccent),
            const SizedBox(width: 16),
            _buildStatCard("Clients VIP", vip.toString(), Icons.star, Colors.purple),
            const SizedBox(width: 16),
            _buildStatCard("Commandes", "0", Icons.shopping_bag_outlined, Colors.orange),
            const SizedBox(width: 16),
            _buildStatCard("Ventes", "0 DA", Icons.attach_money, Colors.green),
          ],
        );
      },
    );
  }

  Widget _buildHeaderWithActionButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Tableau de Bord Clients", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: () => showDialog(context: context, builder: (_) => const AddNewClientDialog()),
          icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
          label: const Text("Ajouter un client", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)),
        ),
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
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)), Icon(icon, color: color, size: 28)]),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String docId) {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text("Supprimer"),
      content: const Text("Voulez-vous vraiment supprimer ce client ?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
        TextButton(onPressed: () {
          FirebaseFirestore.instance.collection('clients').doc(docId).delete();
          Navigator.pop(context);
        }, child: const Text("Supprimer", style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  Widget _buildMobileLayout() => const Center(child: Text("Mode Desktop requis (Largeur > 800px)."));
}