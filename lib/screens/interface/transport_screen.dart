import 'package:flutter/material.dart';
import 'package:drm_ai/modals/new_transport_request_screen.dart';

// --- Modèle de données ---
class TransportItem {
  final String id;
  final String clientName;
  final String destination;
  final String status;
  final String date;
  final Color statusColor;

  TransportItem({
    required this.id,
    required this.clientName,
    required this.destination,
    required this.status,
    required this.date,
    required this.statusColor,
  });
}

class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key});

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  final List<TransportItem> _shipments = [
    TransportItem(id: 'TR001', clientName: 'SARL Essalem', destination: 'Alger', status: 'En Cours', date: '2025-10-25', statusColor: Colors.blue.shade600),
    TransportItem(id: 'TR002', clientName: 'Magasin El Anouar', destination: 'Oran', status: 'Livrée', date: '2025-10-24', statusColor: Colors.green.shade600),
    TransportItem(id: 'TR003', clientName: 'Établissement Zaytoun', destination: 'Constantine', status: 'En Préparation', date: '2025-10-26', statusColor: Colors.amber.shade700),
    TransportItem(id: 'TR004', clientName: 'Particulier (Ahmed)', destination: 'Tlemcen', status: 'Annulée', date: '2025-10-23', statusColor: Colors.red.shade600),
  ];

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  List<TransportItem> _displayedShipments = [];

  @override
  void initState() {
    super.initState();
    _displayedShipments = _shipments;
    _searchController.addListener(_filterShipments);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterShipments);
    _searchController.dispose();
    super.dispose();
  }

  void _filterShipments() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _displayedShipments = _shipments;
      } else {
        _displayedShipments = _shipments.where((item) {
          return item.id.toLowerCase().contains(query) ||
              item.clientName.toLowerCase().contains(query) ||
              item.destination.toLowerCase().contains(query) ||
              item.status.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            if (_isSearching) _buildSearchField(),
            const SizedBox(height: 30),
            _buildStatsRow(),
            const SizedBox(height: 30),
            _buildRealTimeSection(),
            const SizedBox(height: 30),
            _buildShipmentList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0),
      child: TextField(
        controller: _searchController,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: "Rechercher une demande...",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: IconButton(icon: const Icon(Icons.clear, color: Colors.red), onPressed: () => _searchController.clear()),
          suffixIcon: const Icon(Icons.search, color: Colors.blue),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
            const Text("Transport & Logistique", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
          ],
        ),
        Row(
          children: [
            IconButton(icon: Icon(_isSearching ? Icons.close : Icons.search), onPressed: () => setState(() => _isSearching = !_isSearching)),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NewTransportRequestScreen())),
              icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
              label: const Text("Nouvelle Demande", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: _buildStatCard("Coûts Logistiques", "1.2M DA", Icons.paid_outlined, Colors.orange)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatCard("Temps de Livraison", "14H Moy.", Icons.timer_outlined, Colors.teal)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatCard("Livraisons Réussies", "98%", Icons.check_circle_outline, Colors.green)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatCard("Litiges en cours", "2", Icons.report_problem_outlined, Colors.red)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.black54, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
        ],
      ),
    );
  }

  Widget _buildRealTimeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("📍 Suivi des Livraisons en Temps Réel", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                Container(
                  height: 250,
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue.shade100, width: 2)),
                  child: const Center(child: Text("Intégration Google Maps / Leaflet ici", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold))),
                ),
              ],
            ),
          ),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Actions Rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildQuickActionButton("Appel Chauffeur", Icons.phone, Colors.red),
                const SizedBox(height: 10),
                _buildQuickActionButton("Chat Client", Icons.message, Colors.blue),
                const SizedBox(height: 10),
                _buildQuickActionButton("Modifier Route", Icons.edit_road, Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String title, IconData icon, Color color) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, color: Colors.white),
      label: Text(title, style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(backgroundColor: color, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
    );
  }

  Widget _buildShipmentList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Historique des Demandes", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: DataTable(
              columns: const [
                DataColumn(label: Text("ID", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Client", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Destination", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Date", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Statut", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Actions", style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: _displayedShipments.map((item) => DataRow(cells: [
                DataCell(Text(item.id, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(item.clientName)),
                DataCell(Text(item.destination)),
                DataCell(Text(item.date)),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: item.statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(item.status, style: TextStyle(color: item.statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                )),
                DataCell(Row(children: [IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () {}), IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () {})])),
              ])).toList(),
            ),
          ),
        ],
      ),
    );
  }
}