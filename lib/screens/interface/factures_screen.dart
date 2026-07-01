import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../interface/facteur/scanner_facture.dart';
import '../../modals/new_facture_screen.dart';

class FacturesScreen extends StatelessWidget {
  const FacturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    Row(
                      children: const [
                        Expanded(child: _StatCard(title: "Total des factures", value: "1,250", icon: Icons.receipt_long, color: Color(0xFF8B4513))),
                        SizedBox(width: 16),
                        Expanded(child: _StatCard(title: "Montant dû", value: "\$7,500", icon: Icons.payment, color: Colors.redAccent)),
                        SizedBox(width: 16),
                        Expanded(child: _StatCard(title: "Factures Payées", value: "1,190", icon: Icons.check_circle_outline, color: Colors.green)),
                        SizedBox(width: 16),
                        Expanded(child: _StatCard(title: "Factures en Retard", value: "15", icon: Icons.warning_amber_outlined, color: Colors.orange)),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildMonthlyInvoiceChartCard()),
                        const SizedBox(width: 16),
                        Expanded(flex: 1, child: _buildStatusPieChartCard()),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _buildAISummaryCard(),
                    const SizedBox(height: 30),
                    const Text('Liste des factures récentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildFacturesTable(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderWithActionButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Tableau de bord", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ScannerFacture())),
              icon: const Icon(Icons.document_scanner_outlined, color: Colors.white),
              label: const Text("Scanner Facture (AI OCR)", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F51B5),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NewFactureScreen(startMode: 'Manual'))),
              icon: const Icon(Icons.add_shopping_cart_outlined, color: Colors.white),
              label: const Text("Créer une facture", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B4513),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAISummaryCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.indigo.shade600),
                const SizedBox(width: 10),
                const Text('Analyse Intelligente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 30),
            const Text(
              'Tendances : +15% sur les 3 derniers mois. Risque identifié sur 2 factures en attente depuis plus de 30 jours.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyInvoiceChartCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Évolution des factures', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 25),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [FlSpot(0, 1000), FlSpot(1, 1500), FlSpot(2, 1200), FlSpot(3, 1800), FlSpot(4, 1600), FlSpot(5, 2200)],
                      isCurved: true,
                      color: Colors.brown,
                      barWidth: 4,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPieChartCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Distribution des États (%)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(color: Colors.green, value: 80, title: '80%', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    PieChartSectionData(color: Colors.red, value: 15, title: '15%', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    PieChartSectionData(color: Colors.orange, value: 5, title: '5%', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacturesTable() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        width: double.infinity,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
          columns: const [
            DataColumn(label: Text('Référence', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Montant', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('État', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: [
            _buildDataRow("F001250", "Mohamed Ali", "12/10/2023", "550 \$", "Payée", Colors.green),
            _buildDataRow("F001249", "Sarl Tech", "14/10/2023", "1,200 \$", "En attente", Colors.orange),
            _buildDataRow("F001248", "Ahmed Ben Youssef", "15/10/2023", "150 \$", "Retard", Colors.red),
          ],
        ),
      ),
    );
  }

  DataRow _buildDataRow(String id, String client, String date, String amount, String status, Color color) {
    return DataRow(cells: [
      DataCell(Text(id)),
      DataCell(Text(client)),
      DataCell(Text(date)),
      DataCell(Text(amount, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
      DataCell(Row(
        children: [
          IconButton(icon: const Icon(Icons.visibility, color: Colors.blue), onPressed: () {}),
          IconButton(icon: const Icon(Icons.download, color: Colors.grey), onPressed: () {}),
        ],
      )),
    ]);
  }

  Widget _buildFiltersPanel() {
    return Container(
      width: 250,
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Filtres", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          const TextField(decoration: InputDecoration(labelText: "Client", prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 15),
          DropdownButtonFormField(items: const [], onChanged: (v) {}, decoration: const InputDecoration(labelText: "État")),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}