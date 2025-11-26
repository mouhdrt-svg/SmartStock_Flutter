// lib/screens/finance_et_comptabilite_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 👇 استيراد الصفحة الجديدة (تأكد أن الملف موجود في نفس المجلد)
import 'package:smartstock/modals/comptabilite_screen.dart';

class FinanceEtComptabiliteScreen extends StatelessWidget {
  const FinanceEtComptabiliteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🎨 Couleurs et design sombre uniforme
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color primaryTextColor = Colors.white;
    // Couleur d'accentuation pour l'unité financière : Bleu
    const Color financeAccentColor = Color(0xFF42A5F5);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Barre de titre، بحث وزر إضافة (تم إضافة زر العودة هنا)
            _buildHeaderAndSearch(context, financeAccentColor, cardBackgroundColor, primaryTextColor),

            const SizedBox(height: 24),

            // 2. Cartes de statistiques principales (KPIs)
            _buildKpiRow(financeAccentColor, cardBackgroundColor, primaryTextColor),

            const SizedBox(height: 30),

            // 3. Analyse des flux de trésorerie (Cash Flow Chart)
            _buildCashFlowChart(financeAccentColor, cardBackgroundColor, primaryTextColor),

            const SizedBox(height: 30),

            // 4. Tableaux financiers principaux
            _buildFinancialTables(financeAccentColor, cardBackgroundColor, primaryTextColor),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Fonctions de construction de base
  // -------------------------------------------------------------------------

  Widget _buildHeaderAndSearch(BuildContext context, Color accentColor, Color cardColor, Color textColor) {
    return Row(
      children: [
        // 👇 الزر الجديد: أيقونة للعودة/القائمة الرئيسية
        IconButton(
          icon: Icon(Icons.menu, color: accentColor, size: 30),
          onPressed: () {
            // يستخدم للعودة إلى الشاشة السابقة في مكدس التنقل
            Navigator.pop(context);
          },
        ),
        const SizedBox(width: 16),

        Text(
          "Finance et Comptabilité", // الترجمة: المالية والمحاسبة
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
            fontFamily: 'Cairo',
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 250,
          child: TextField(
            textAlign: TextAlign.left, // تغيير المحاذاة لكي تناسب النص الفرنسي
            decoration: InputDecoration(
              hintText: "Rechercher facture ou écriture...", // الترجمة: ابحث عن فاتورة أو قيد
              hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
              prefixIcon: Icon(Icons.search, size: 20, color: accentColor),
              filled: true,
              fillColor: cardColor,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Colors.white24)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Colors.white24)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: accentColor, width: 2)),
            ),
            style: TextStyle(color: textColor),
          ),
        ),
        const SizedBox(width: 16),

        // 👇 زر الإضافة
        ElevatedButton.icon(
          onPressed: () {
            // التنقل إلى صفحة ComptabiliteScreen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ComptabiliteScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add, size: 18, color: Colors.black),
          label: const Text("Ajouter Écriture", style: TextStyle(color: Colors.black)), // الترجمة: إضافة قيد
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiRow(Color accentColor, Color cardColor, Color textColor) {
    return Row(
      children: [
        _buildKpiCard(
            title: "Revenus Totaux", // الترجمة: إجمالي الإيرادات
            value: "\$450,890.00",
            icon: Icons.attach_money,
            color: Colors.green.shade400,
            cardColor: cardColor,
            textColor: textColor),
        _buildKpiCard(
            title: "Dépenses Totales", // الترجمة: إجمالي المصروفات
            value: "\$210,500.00",
            icon: Icons.money_off,
            color: Colors.red.shade400,
            cardColor: cardColor,
            textColor: textColor),
        _buildKpiCard(
            title: "Solde de Trésorerie Actuel", // الترجمة: الرصيد النقدي الحالي
            value: "\$240,390.00",
            icon: Icons.account_balance_wallet,
            color: accentColor,
            cardColor: cardColor,
            textColor: textColor),
        _buildKpiCard(
            title: "Factures en Attente", // الترجمة: الفواتير المستحقة
            value: "15 Factures", // الترجمة: 15 فاتورة
            icon: Icons.receipt_long,
            color: Colors.orange.shade400,
            cardColor: cardColor,
            textColor: textColor),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required Color textColor,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // 5. Fonctions de graphiques et tableaux
  // -------------------------------------------------------------------------

  Widget _buildCashFlowChart(Color accentColor, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "📈 Analyse Mensuelle des Flux de Trésorerie", // الترجمة: تحليل التدفق النقدي الشهري
            style: TextStyle(color: accentColor, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white12, height: 20),
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 11,
                minY: 0,
                maxY: 100,
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 8.0,
                        child: Text(_getMonthLabel(value.toInt()), style: TextStyle(color: textColor, fontSize: 10)),
                      ),
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) => Text('${value.toInt()}K', style: TextStyle(color: textColor, fontSize: 10)),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: true, border: Border.all(color: Colors.white12)),
                gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 25, getDrawingHorizontalLine: (value) => const FlLine(color: Colors.white12, strokeWidth: 1)),
                lineBarsData: [
                  // الإيرادات (أخضر) - Revenus (Vert)
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 35), FlSpot(1, 45), FlSpot(2, 55), FlSpot(3, 40), FlSpot(4, 65), FlSpot(5, 75),
                      FlSpot(6, 60), FlSpot(7, 80), FlSpot(8, 70), FlSpot(9, 85), FlSpot(10, 95), FlSpot(11, 88)
                    ],
                    isCurved: true,
                    color: Colors.green.shade400,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                  // المصروفات (أحمر) - Dépenses (Rouge)
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 20), FlSpot(1, 25), FlSpot(2, 30), FlSpot(3, 35), FlSpot(4, 40), FlSpot(5, 50),
                      FlSpot(6, 45), FlSpot(7, 55), FlSpot(8, 50), FlSpot(9, 60), FlSpot(10, 70), FlSpot(11, 65)
                    ],
                    isCurved: true,
                    color: Colors.red.shade400,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthLabel(int month) {
    // الترجمة الفرنسية لأسماء الأشهر
    const months = ['Janv', 'Fév', 'Mars', 'Avril', 'Mai', 'Juin', 'Juill', 'Août', 'Sept', 'Oct', 'Nov', 'Déc'];
    return months[month];
  }

  Widget _buildFinancialTables(Color accentColor, Color cardColor, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // جدول الفواتير المستحقة (المقبوضات)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "📝 Factures Clients (Comptes à Recevoir)", // الترجمة: الفواتير المستحقة (المقبوضات)
                  style: TextStyle(color: accentColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(color: Colors.white12, height: 20),
                const SizedBox(
                  height: 350,
                  child: Center(
                    child: Text("Liste des factures clients non encore encaissées.", style: TextStyle(color: Colors.white54)), // الترجمة
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        // جدول المدفوعات المعلقة (المصروفات)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "💸 Paiements Fournisseurs (Comptes à Payer)", // الترجمة: المدفوعات المعلقة (المصروفات)
                  style: TextStyle(color: accentColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(color: Colors.white12, height: 20),
                const SizedBox(
                  height: 350,
                  child: Center(
                    child: Text("Liste des paiements en attente aux fournisseurs ou dépenses opérationnelles.", style: TextStyle(color: Colors.white54)), // الترجمة
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}