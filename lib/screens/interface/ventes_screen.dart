import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../modals/bon_commande.dart';
import 'package:drm_ai/screens/interface/detail/vente/scanner_vente.dart';

// 🔗 استيراد الملفات الـ 10 الأصلية
import 'package:drm_ai/screens/interface/document vente/devis_screen.dart';
import 'package:drm_ai/screens/interface/document vente/devis_list_screen.dart';
import 'package:drm_ai/screens/interface/document vente/commande_screen.dart';
import 'package:drm_ai/screens/interface/document vente/commande_list_screen.dart';
import 'package:drm_ai/screens/interface/document vente/bl_screen.dart';
import 'package:drm_ai/screens/interface/document vente/bl_list_screen.dart';
import 'package:drm_ai/screens/interface/document vente/facture_screen.dart';
import 'package:drm_ai/screens/interface/document vente/facture_list_screen.dart';
import 'package:drm_ai/screens/interface/document vente/bon_recu_screen.dart';
import 'package:drm_ai/screens/interface/document vente/bon_recu_list_screen.dart';
import 'package:drm_ai/screens/interface/document vente/marketing_ai_screen.dart';

class VentesScreen extends StatelessWidget {
  const VentesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F2F5),
        body: Row(
          children: [
            // 1. Sidebar الداخلي للمبيعات (قائمة الوثائق الـ 10)
            _buildInternalSidebar(context),

            // 2. المحتوى الرئيسي
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 30),
                    _buildStatsRow(),
                    const SizedBox(height: 30),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildSalesChartCard()),
                        const SizedBox(width: 20),
                        Expanded(flex: 1, child: _buildQuickActionsCard()),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _buildSalesTable(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Sidebar الداخلي للأصل ---
  Widget _buildInternalSidebar(BuildContext context) {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF1E88E5),
            child: Row(
              children: const [
                Icon(Icons.folder_shared, color: Colors.white),
                SizedBox(width: 10),
                Text("Documents Vente", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildSidebarItem(context, "Nouveau Devis", Icons.insert_drive_file, const DevisScreen()),
                _buildSidebarItem(context, "Liste des Devis", Icons.list, const DevisListScreen()),
                const Divider(),
                _buildSidebarItem(context, "Bon de Commande", Icons.shopping_bag, const CommandeScreen()),
                _buildSidebarItem(context, "Liste Commandes", Icons.list_alt, const CommandeListScreen()),
                const Divider(),
                _buildSidebarItem(context, "Bon de Livraison (BL)", Icons.local_shipping, const BlScreen()),
                _buildSidebarItem(context, "Liste des BL", Icons.inventory, const BlListScreen()),
                const Divider(),
                _buildSidebarItem(context, "Facture de Vente", Icons.receipt, const FactureScreen()),
                _buildSidebarItem(context, "Liste des Factures", Icons.receipt_long, const FactureListScreen()),
                const Divider(),
                _buildSidebarItem(context, "Bon de Reçu", Icons.check_circle, const BonRecuScreen()),
                _buildSidebarItem(context, "Liste des Reçus", Icons.assignment, const BonRecuListScreen()),
                const Divider(),
                // زر Marketing AI
                ListTile(
                  leading: const Icon(Icons.auto_awesome, color: Colors.deepPurple),
                  title: const Text("Marketing AI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MarketingAiScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(BuildContext context, String title, IconData icon, Widget destination) {
    return ListTile(
      leading: Icon(icon, size: 20, color: Colors.blueGrey),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destination)),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Ventes & Commandes", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
            Text("Gérez vos transactions et documents commerciaux", style: TextStyle(color: Colors.grey)),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ScannerVenteScreen())),
              icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
              label: const Text("Scanner Vente", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade600,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: () {
                showDialog(context: context, builder: (context) => const NewCommandeDialog());
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("Générer Commande", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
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
      children: [
        Expanded(child: _buildStatCard("Revenu Total", "152,400 DA", "+12.5%", Icons.monetization_on, Colors.green)),
        const SizedBox(width: 20),
        Expanded(child: _buildStatCard("Commandes en Attente", "12 Cmds", "5 urgentes", Icons.pending_actions, Colors.orange)),
        const SizedBox(width: 20),
        Expanded(child: _buildStatCard("Nouveaux Clients", "35", "+5 cette semaine", Icons.person_add_alt_1, Colors.blue)),
        const SizedBox(width: 20),
        Expanded(child: _buildStatCard("Taux de Conversion", "82%", "Objectif: 85%", Icons.trending_up, Colors.purple)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String trend, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 30),
              Text(trend, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
        ],
      ),
    );
  }

  Widget _buildSalesChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Évolution mensuelle des Ventes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: true),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4.5), FlSpot(5, 6)],
                    isCurved: true,
                    color: Colors.blueAccent,
                    barWidth: 4,
                    dotData: FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Actions Rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildQuickActionItem(Icons.receipt_long, "Gérer les factures", "3 factures impayées", Colors.blueGrey),
          _buildQuickActionItem(Icons.list_alt, "Vérifier les stocks", "8 produits en alerte", Colors.orange),
          _buildQuickActionItem(Icons.local_shipping, "Suivi Livraisons", "5 colis en route", Colors.cyan),
          _buildQuickActionItem(Icons.people, "Fidélité Clients", "Programme de points", Colors.pink),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(IconData icon, String title, String subtitle, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () {},
    );
  }

  Widget _buildSalesTable() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Dernières Commandes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
              columns: const [
                DataColumn(label: Text("N° Commande", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Client", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Montant", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Statut", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Action", style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: [
                _buildDataRow("CMD-9921", "Sarl El Afra", "45,000 DA", "Livré", Colors.green),
                _buildDataRow("CMD-9922", "Ets Ziani", "12,500 DA", "En cours", Colors.orange),
                _buildDataRow("CMD-9923", "Boulangerie Benali", "3,200 DA", "Annulé", Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildDataRow(String id, String client, String amount, String status, Color color) {
    return DataRow(cells: [
      DataCell(Text(id, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Text(client)),
      DataCell(Text(amount)),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
      DataCell(IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})),
    ]);
  }
}