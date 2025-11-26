import 'package:flutter/material.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  // 🎨 ألوان الثيم (Dark Theme) لتتناسب مع الداشبورد الرئيسي
  final Color backgroundColor = const Color(0xFF1B263B);
  final Color surfaceColor = const Color(0xFF283A59);

  // ألوان الأقسام
  final Color colOrders = Colors.blueAccent;
  final Color colMRP = Colors.amber.shade700;
  final Color colQC = Colors.purpleAccent;
  final Color colMachines = Colors.tealAccent;
  final Color colStock = Colors.greenAccent;
  final Color colReports = Colors.indigoAccent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Production Manager",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
            ),
            Text(
              "Usine Principale - Zone A",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
              onPressed: () {}
          ),
          IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {}
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 📊 شريط الحالة السريع (KPIs Summary)
            SizedBox(
              height: 110,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildKpiCard("OEF (Efficacité)", "87%", Icons.speed, Colors.cyan),
                  _buildKpiCard("Production Jour", "1,250 m", Icons.trending_up, Colors.green),
                  _buildKpiCard("Rejets (QC)", "2.1%", Icons.bug_report, Colors.redAccent),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 2. 🏭 الشبكة الرئيسية (Grid Menu)
            const Text(
              "Tableau de Bord",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2, // عمودين
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.1,
              children: [
                _buildMenuCard("Ordres de Fab.", "5 En cours", Icons.list_alt, colOrders, () {}),
                _buildMenuCard("MRP (Besoins)", "3 Alertes MP", Icons.layers, colMRP, () {}),
                _buildMenuCard("Contrôle Qualité", "12 Vérifiés", Icons.verified_user, colQC, () {}),
                _buildMenuCard("État Machines", "1 Arrêt Maint.", Icons.precision_manufacturing, colMachines, () {}),
                _buildMenuCard("Stock MP", "LDPE: Critique", Icons.warehouse, colStock, () {}),
                _buildMenuCard("Rapports", "Mensuel Prêt", Icons.bar_chart, colReports, () {}),
              ],
            ),

            const SizedBox(height: 30),

            // 3. ⚠️ قسم التنبيهات السريعة
            const Text(
              "Alertes Critiques (MRP)",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  _buildAlertRow("LDPE Granules", "Stock actuel: 120kg", "Requis: 500kg"),
                  const Divider(color: Colors.white10),
                  _buildAlertRow("Masterbatch Blue", "Stock actuel: 5kg", "Requis: 20kg"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 4. ⚙️ حالة الآلات المباشرة
            const Text(
              "Ligne de Production A",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildMachineStatus("Extrudeuse 01", "En marche", Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _buildMachineStatus("Bobineuse 02", "Maintenance", Colors.orange)),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: colOrders,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Nouvel Ordre", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  // --- 🛠 Widgets المساعدة ---

  Widget _buildMenuCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 28),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: color.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.2), surfaceColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildAlertRow(String item, String current, String required) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("$current  •  Requis: $required", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(5)),
            child: const Text("URGENT", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildMachineStatus(String name, String status, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(15),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 5),
              Text(status, style: TextStyle(color: color, fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }
}