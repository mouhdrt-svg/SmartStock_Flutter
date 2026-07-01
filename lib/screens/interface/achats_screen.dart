import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../modals/new_purchase_order_dialog.dart';

// ═══════════════════════════════════════════════
//  THEME CONSTANTS
// ═══════════════════════════════════════════════
class _AiTheme {
  static const Color bg          = Color(0xFF0A0E1A);
  static const Color surface     = Color(0xFF0D1117);
  static const Color card        = Color(0xFF161B27);
  static const Color border      = Color(0xFF1E2A3A);
  static const Color neonBlue    = Color(0xFF00D4FF);
  static const Color neonPurple  = Color(0xFF7B2FFF);
  static const Color neonCyan    = Color(0xFF00FFD4);
  static const Color neonGreen   = Color(0xFF00FF88);
  static const Color neonOrange  = Color(0xFFFF8C00);
  static const Color neonRed     = Color(0xFFFF3860);
  static const Color textPrimary = Color(0xFFE8F4FF);
  static const Color textSecond  = Color(0xFF7A8FA6);
}

// ═══════════════════════════════════════════════
//  MAIN SCREEN
// ═══════════════════════════════════════════════
class AchatsScreen extends StatefulWidget {
  const AchatsScreen({super.key});

  @override
  State<AchatsScreen> createState() => _AchatsScreenState();
}

class _AchatsScreenState extends State<AchatsScreen>
    with TickerProviderStateMixin {

  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double>   _pulseAnim;
  late Animation<Offset>   _slideAnim;

  int _alertIndex = 0;

  // ✅ البيانات أصبحت متغير حالة عام
  final List<Map<String, dynamic>> _tableData = [
    {"id": "FAC-2025-081", "supplier": "SARL Hadjout Métal",       "amount": "485 000 DA",   "payment": "Virement", "status": "Payée",       "aiRisk": "stable"},
    {"id": "BC-2025-079",  "supplier": "EURL Algiers Logistics",   "amount": "212 500 DA",   "payment": "Chèque",   "status": "En Attente",  "aiRisk": "medium"},
    {"id": "FAC-2025-075", "supplier": "SPA El Badr Distribution", "amount": "1 050 000 DA", "payment": "Virement", "status": "Part. Payée", "aiRisk": "medium"},
    {"id": "BC-2025-070",  "supplier": "SARL Cevital Agro",        "amount": "320 000 DA",   "payment": "Espèces",  "status": "Payée",       "aiRisk": "stable"},
    {"id": "FAC-2025-065", "supplier": "EURL Trans-Est Supply",    "amount": "762 000 DA",   "payment": "Chèque",   "status": "En Retard",   "aiRisk": "high"},
  ];

  final List<String> _aiAlerts = [
    "🤖  IA · SARL Hadjout Métal : prix Métal +8% prévu avant le 15. Commander maintenant.",
    "📊  IA · Trésorerie : flux négatif détecté en Semaine 3. Action recommandée.",
    "⚠️  IA · EURL Trans-Est Supply : risque de retard logistique élevé (score 34/100).",
    "✅  IA · TVA Récupérable : déclaration optimisée possible — économie estimée 42 000 DA.",
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (!mounted) return false;
      setState(() => _alertIndex = (_alertIndex + 1) % _aiAlerts.length);
      _slideController.forward(from: 0);
      return true;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ✅ دالة showDialog لتعديل بيانات الصف
  void _showEditRowDialog(BuildContext context, int index) {
    final item = _tableData[index];
    final supplierCtrl = TextEditingController(text: item['supplier']);
    final amountCtrl   = TextEditingController(text: item['amount']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _AiTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _AiTheme.neonPurple.withOpacity(0.4)),
        ),
        title: Row(
          children: [
            Icon(Icons.edit_outlined, color: _AiTheme.neonPurple, size: 20),
            const SizedBox(width: 8),
            const Text(
              "Modifier les données",
              style: TextStyle(
                color: _AiTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fournisseur
            _buildDarkTextField(
              controller: supplierCtrl,
              label: "Nom du Fournisseur",
              icon: Icons.business_outlined,
            ),
            const SizedBox(height: 16),
            // Montant
            _buildDarkTextField(
              controller: amountCtrl,
              label: "Montant TTC (DA)",
              icon: Icons.payments_outlined,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              "Annuler",
              style: TextStyle(color: _AiTheme.textSecond),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              // ✅ تحديث البيانات بـ setState
              setState(() {
                _tableData[index]['supplier'] = supplierCtrl.text.trim();
                _tableData[index]['amount']   = amountCtrl.text.trim();
              });
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.save_outlined, size: 16),
            label: const Text("Enregistrer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: _AiTheme.neonPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ TextFormField بتصميم Cyber-Dark
  Widget _buildDarkTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: _AiTheme.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _AiTheme.textSecond, fontSize: 13),
        prefixIcon: Icon(icon, color: _AiTheme.neonBlue, size: 18),
        filled: true,
        fillColor: _AiTheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _AiTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _AiTheme.neonPurple, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _AiTheme.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AiTheme.bg,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildAiAlertBanner(),
            const SizedBox(height: 24),
            _buildStatsGrid(),
            const SizedBox(height: 28),
            _buildTableSection(),
            const SizedBox(height: 24),
            _buildAiReportButton(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _AiTheme.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: _AiTheme.neonBlue),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AiTheme.neonGreen,
                boxShadow: [
                  BoxShadow(
                    color: _AiTheme.neonGreen.withOpacity(_pulseAnim.value),
                    blurRadius: 10, spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            "Plateforme IA · Achats",
            style: TextStyle(
              color: _AiTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _AiTheme.border),
      ),
    );
  }

  // ── Header ───────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Unité d'Achats Intelligence",
              style: TextStyle(fontSize: 13, color: _AiTheme.neonBlue.withOpacity(0.8)),
            ),
            const Text(
              "Tableau de Bord IA",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _AiTheme.textPrimary,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => const NewPurchaseOrderDialog(),
          ),
          icon: const Icon(Icons.add_shopping_cart, size: 18),
          label: const Text("Nouvelle Commande"),
          style: ElevatedButton.styleFrom(
            backgroundColor: _AiTheme.neonPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 8,
            shadowColor: _AiTheme.neonPurple.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  // ── AI Alert Banner ──────────────────────────
  Widget _buildAiAlertBanner() {
    return SlideTransition(
      position: _slideAnim,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _AiTheme.neonPurple.withOpacity(0.15),
              _AiTheme.neonBlue.withOpacity(0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _AiTheme.neonPurple.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Icon(
                Icons.auto_awesome,
                color: _AiTheme.neonPurple.withOpacity(0.5 + _pulseAnim.value * 0.5),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _aiAlerts[_alertIndex],
                style: const TextStyle(
                  color: _AiTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _AiTheme.neonPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${_alertIndex + 1}/${_aiAlerts.length}",
                style: const TextStyle(color: _AiTheme.neonPurple, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Stats Grid ───────────────────────────────
  Widget _buildStatsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _AiStatCard(
              title: "Prédiction Trésorerie",
              value: "4 580 000 DA",
              icon: Icons.trending_up_rounded,
              accentColor: _AiTheme.neonGreen,
              badge: "+12% prévu",
              badgePositive: true,
              pulseAnim: _pulseAnim,
            )),
            const SizedBox(width: 14),
            Expanded(child: _AiStatCard(
              title: "Risque Rupture Stock",
              value: "3 Produits",
              icon: Icons.warning_amber_rounded,
              accentColor: _AiTheme.neonOrange,
              badge: "Critique",
              badgePositive: false,
              pulseAnim: _pulseAnim,
            )),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _AiStatCard(
              title: "TVA & Fiscal IA",
              value: "238 700 DA",
              icon: Icons.receipt_long_outlined,
              accentColor: _AiTheme.neonCyan,
              badge: "Taux 19%",
              badgePositive: true,
              pulseAnim: _pulseAnim,
            )),
            const SizedBox(width: 14),
            Expanded(child: _AiStatCard(
              title: "Score Fiabilité Fourn.",
              value: "78 / 100",
              icon: Icons.verified_outlined,
              accentColor: _AiTheme.neonPurple,
              badge: "AI Score",
              badgePositive: true,
              pulseAnim: _pulseAnim,
            )),
          ],
        ),
      ],
    );
  }

  // ── Table Section ────────────────────────────
  Widget _buildTableSection() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Commandes Récentes",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _AiTheme.textPrimary,
                ),
              ),
              _neonBadge("${_tableData.length} entrées", _AiTheme.neonBlue),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              headingRowHeight: 42,
              dataRowMinHeight: 58,
              dataRowMaxHeight: 68,
              headingRowColor: MaterialStateProperty.all(
                _AiTheme.neonBlue.withOpacity(0.05),
              ),
              border: TableBorder(
                horizontalInside: BorderSide(color: _AiTheme.border, width: 1),
              ),
              columns: const [
                DataColumn(label: _ColHeader("N° Bon/Fact.")),
                DataColumn(label: _ColHeader("Fournisseur")),
                DataColumn(label: _ColHeader("Montant TTC")),
                DataColumn(label: _ColHeader("Paiement")),
                DataColumn(label: _ColHeader("Statut")),
                DataColumn(label: _ColHeader("AI Risk")),
                DataColumn(label: _ColHeader("Action")),
              ],
              rows: List.generate(
                _tableData.length,
                    (i) => _buildRow(_tableData[i], i), // ✅ نمرر الـ index
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ أضفنا index كمعامل
  DataRow _buildRow(Map<String, dynamic> item, int index) {
    // Status
    Color statusColor;
    IconData statusIcon;
    switch (item['status']) {
      case 'Payée':       statusColor = _AiTheme.neonGreen;  statusIcon = Icons.check_circle_outline;  break;
      case 'Part. Payée': statusColor = _AiTheme.neonBlue;   statusIcon = Icons.timelapse_outlined;    break;
      case 'En Attente':  statusColor = _AiTheme.neonOrange; statusIcon = Icons.hourglass_empty;       break;
      case 'En Retard':   statusColor = _AiTheme.neonRed;    statusIcon = Icons.warning_amber_rounded; break;
      default:            statusColor = _AiTheme.textSecond; statusIcon = Icons.help_outline;
    }

    // Payment
    IconData payIcon;
    switch (item['payment']) {
      case 'Virement': payIcon = Icons.account_balance_outlined; break;
      case 'Chèque':   payIcon = Icons.receipt_outlined;         break;
      case 'Espèces':  payIcon = Icons.payments_outlined;        break;
      default:         payIcon = Icons.payment_outlined;
    }

    // AI Risk
    Color riskColor;
    String riskLabel;
    IconData riskIcon;
    switch (item['aiRisk']) {
      case 'stable': riskColor = _AiTheme.neonGreen;  riskLabel = "Stable";   riskIcon = Icons.shield_outlined;       break;
      case 'medium': riskColor = _AiTheme.neonOrange; riskLabel = "Modéré";   riskIcon = Icons.trending_flat_rounded; break;
      case 'high':   riskColor = _AiTheme.neonRed;    riskLabel = "Risque ↑"; riskIcon = Icons.bolt_rounded;          break;
      default:       riskColor = _AiTheme.textSecond; riskLabel = "N/A";      riskIcon = Icons.help_outline;
    }

    return DataRow(cells: [
      // N° Bon
      DataCell(Text(item['id']!,
          style: const TextStyle(
              color: _AiTheme.neonCyan,
              fontWeight: FontWeight.bold,
              fontSize: 12))),

      // Fournisseur
      DataCell(Row(children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: _AiTheme.neonPurple.withOpacity(0.15),
          child: Text(
            (item['supplier'] as String)[0],
            style: const TextStyle(
                color: _AiTheme.neonPurple,
                fontWeight: FontWeight.bold,
                fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Text(item['supplier']!,
            style: const TextStyle(color: _AiTheme.textPrimary, fontSize: 13)),
      ])),

      // Montant
      DataCell(Text(item['amount']!,
          style: const TextStyle(
              color: _AiTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 13))),

      // Paiement
      DataCell(Row(children: [
        Icon(payIcon, size: 15, color: _AiTheme.textSecond),
        const SizedBox(width: 5),
        Text(item['payment']!,
            style: const TextStyle(color: _AiTheme.textSecond, fontSize: 13)),
      ])),

      // Statut
      DataCell(_neonBadge(item['status']!, statusColor, icon: statusIcon)),

      // AI Risk
      DataCell(_neonBadge(riskLabel, riskColor, icon: riskIcon)),

      // ✅ Action — PopupMenuButton
      DataCell(
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: _AiTheme.textSecond),
          color: _AiTheme.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: _AiTheme.border),
          ),
          onSelected: (value) {
            if (value == 'edit') {
              _showEditRowDialog(context, index);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: const [
                  Icon(Icons.edit_outlined, color: _AiTheme.neonPurple, size: 18),
                  SizedBox(width: 10),
                  Text(
                    "Modifier les données",
                    style: TextStyle(color: _AiTheme.textPrimary, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  // ── AI Report Button ─────────────────────────
  Widget _buildAiReportButton() {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (_, child) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _AiTheme.neonPurple.withOpacity(0.2 + _pulseAnim.value * 0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: child,
        ),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.auto_awesome, size: 20),
          label: const Text(
            "Générer Rapport Prédictif IA (PDF)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _AiTheme.card,
            foregroundColor: _AiTheme.neonPurple,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: _AiTheme.neonPurple.withOpacity(0.5), width: 1.5),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────
  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _AiTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AiTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _neonBadge(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  AI STAT CARD
// ═══════════════════════════════════════════════
class _AiStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String badge;
  final bool badgePositive;
  final Animation<double> pulseAnim;

  const _AiStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.badge,
    required this.badgePositive,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseAnim,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _AiTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.05 + pulseAnim.value * 0.05),
              blurRadius: 16,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (badgePositive ? _AiTheme.neonGreen : _AiTheme.neonRed)
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: badgePositive ? _AiTheme.neonGreen : _AiTheme.neonRed,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(color: _AiTheme.textSecond, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: accentColor)),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  COLUMN HEADER HELPER
// ═══════════════════════════════════════════════
class _ColHeader extends StatelessWidget {
  final String text;
  const _ColHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            color: _AiTheme.neonBlue,
            fontWeight: FontWeight.bold,
            fontSize: 12));
  }
}